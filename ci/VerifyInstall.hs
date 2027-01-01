{-# LANGUAGE OverloadedStrings #-}

module Main (main) where

import Control.Exception (bracket)
import Control.Monad (forM_, unless, void)
import Data.Aeson (Value(..), toJSON, eitherDecodeStrict', encode, object, withObject, (.:), (.:?), (.=))
import qualified Data.Aeson.KeyMap as Keys
import Data.Aeson.Types (parseEither)
import qualified Data.ByteString as Bytes
import qualified Data.ByteString.Lazy as Lazy
import Data.Foldable (toList)
import Data.List (isInfixOf, isPrefixOf, isSuffixOf, stripPrefix)
import qualified Data.Set as Set
import qualified Data.Text as Text
import qualified Data.Yaml as Yaml
import System.Directory
  ( canonicalizePath, copyFile, createDirectory, createDirectoryIfMissing
  , doesPathExist, withCurrentDirectory, getCurrentDirectory, getTemporaryDirectory, listDirectory, removeFile, removePathForcibly, renameFile
  )
import System.Environment (getArgs, getEnv)
import System.Exit (ExitCode(..), die)
import System.FilePath ((</>), takeDirectory)
import System.IO (IOMode(WriteMode), hFlush, stdout, withBinaryFile)
import System.IO.Error (ioeGetErrorString, isDoesNotExistError, tryIOError)
import System.Posix.Temp (mkdtemp)
import System.Process
  ( CreateProcess(..), StdStream(UseHandle), proc, readCreateProcessWithExitCode
  , readProcess, waitForProcess, withCreateProcess
  )
import System.Timeout (timeout)
import Verification.Cabal.Origin
  ( Expected(..), verifyBinary, verifyFile, verifyOrigin, verifyReceipt )
import Verification.Cabal.Plan
  ( Component, Plan, SHA256, Unit, compilerAbi, compilerId, decodePlan, depends
  , parseSHA256, select, sha256, unitId
  )

demo :: String
demo = "sec-edgar-demo"

indexState :: String
indexState = "2027-01-01T13:59:34Z"

fixturePath :: FilePath
fixturePath = "fixtures/submissions.json"

terminalFiles :: [FilePath]
terminalFiles =
  [ "ci/terminal-smoke.sh", "ci/terminal/Main.hs", "ci/terminal/terminal.c"
  , "ci/terminal/sec-edgar-terminal-smoke.cabal", "ci/terminal/stack.yaml", "ci/terminal/stack.yaml.lock"
  ]

secureRepo :: String
secureRepo = "https://hackage.haskell.org/"

data Release = Release
  { releaseName :: String, releaseVersion :: String, releaseDigest :: SHA256 }

release :: String -> String -> Release
release name digest = Release name "0.1.3.1"
  (maybe (error ("Invalid release digest: " ++ name)) id (parseSHA256 digest))

apiRelease, clientRelease :: Release
apiRelease = release "sec-edgar-api"
  "d6a1bf163d3430dd5fe39fbec6607d1d80c35ef74b18656a2bd2be2be541e581"
clientRelease = release "sec-edgar-client"
  "990e813646382276412ec39bb467580c5c330236224c20ad11718ade6146abbf"

main :: IO ()
main = do
  args <- getArgs
  outcome <- tryIOError $ case args of
    [] -> installedRehearsal
    ["--check-origins"] -> offlineOrigins
    ["--help"] -> putStrLn "Usage: bash ci/verify-install.sh [--check-origins]"
    _ -> fail "Usage: bash ci/verify-install.sh [--check-origins]"
  either (die . ("Installed rehearsal: " ++) . ioeGetErrorString) pure outcome

require :: String -> Bool -> IO ()
require message ok = unless ok (fail message)

cleanRevision :: IO String
cleanRevision = do
  currentDir <- getCurrentDirectory >>= canonicalizePath
  root <- readProcess "git" ["rev-parse", "--show-toplevel"] "" >>= canonicalizePath . trimLine
  require "Run from the root of a clean Git checkout" (root == currentDir)
  status <- readProcess "git" ["status", "--porcelain"] ""
  require "Run the installed rehearsal from a clean Git checkout" (null status)
  trimLine <$> readProcess "git" ["rev-parse", "HEAD"] ""
  where trimLine = reverse . dropWhile (== '\n') . reverse

installedRehearsal :: IO ()
installedRehearsal = do
  revision <- cleanRevision
  root <- getCurrentDirectory
  let outputDir = root </> ".ci"
      output = outputDir </> "installed.json"
  old <- tryIOError (removeFile output)
  either (\err -> unless (isDoesNotExistError err) (ioError err)) pure old
  tmp <- getTemporaryDirectory >>= canonicalizePath
  bracket (mkdtemp (tmp </> "sec-edgar-demo-")) removePathForcibly $ \work -> do
    report <- rehearse root work revision
    after <- cleanRevision
    require "Checkout changed during rehearsal" (after == revision)
    createDirectoryIfMissing True outputDir
    let staged = output ++ ".new"
    Lazy.writeFile staged (encode report <> "\n")
    renameFile staged output
  putStrLn "Installed rehearsal passed. Evidence written to .ci/installed.json"

rehearse :: FilePath -> FilePath -> String -> IO Value
rehearse root work revision = do
  path <- getEnv "PATH"
  stackRoot <- reverse . dropWhile (== '\n') . reverse <$> readProcess "stack" ["path", "--stack-root"] ""
  let home = work </> "home"
      cabal = work </> "cabal"
      output = work </> "bin"
      build = work </> "build"
      toolEnv = [("PATH", path), ("HOME", home), ("CABAL_DIR", cabal),
                 ("GHC_ENVIRONMENT", "-"), ("LANG", "C.UTF-8"), ("TMPDIR", work)]
      runCabal dir = runChecked dir toolEnv "cabal"
  mapM_ createDirectory [home, cabal, output]
  writeFile (cabal </> "config") $ unlines
    ["repository hackage.haskell.org", "  url: " ++ secureRepo, "  secure: True"]
  runCabal root ["check"]
  runCabal root ["sdist", "--ignore-project", "-v0", "--output-directory=" ++ work,
                 "--builddir=" ++ work </> "sdist"]
  names <- listDirectory work
  archiveName <- case filter (\name -> (demo ++ "-") `isPrefixOf` name && ".tar.gz" `isSuffixOf` name) names of
    [name] -> pure name
    _ -> fail "Expected one Demo source archive"
  let archive = work </> archiveName
      prefix = take (length archiveName - length (".tar.gz" :: String)) archiveName
      version = drop (length demo + 1) prefix
      planPath = build </> "cache/plan.json"
  archiveHash <- sha256 <$> Bytes.readFile archive
  putStrLn ("Revision " ++ revision ++ "\n" ++ archiveName ++ " SHA-256 " ++ show archiveHash
            ++ "\nIndex state " ++ indexState)
  hFlush stdout

  fixture <- archiveMember root work archive prefix fixturePath "archive-fixture"
  let terminalSource = "terminal-source"
  forM_ terminalFiles $ \file -> do
    let destination = terminalSource </> file
    createDirectoryIfMissing True (takeDirectory (work </> destination))
    void (archiveMember root work archive prefix file destination)
  lock <- archiveMember root work archive prefix "stack.yaml.lock" "archive-lock"
  fixtures <- Bytes.readFile fixture
  lockEntries <- readLock lock
  apiDescriptor <- descriptorPin lockEntries apiRelease
  clientDescriptor <- descriptorPin lockEntries clientRelease
  verifyLockControls apiDescriptor
  noReceipt

  writeFile (work </> "cabal.project") ("packages: ./" ++ archiveName ++ "\n")
  runCabal work ["update"]
  runCabal work ["install", "exe:" ++ demo, "-j4", "--index-state=" ++ indexState,
                 "--builddir=" ++ build, "--install-method=copy", "--installdir=" ++ output]

  -- Cabal v2-install copies the project's tarball into its build directory.
  -- Bind the plan to that exact staged path and to the digest computed before installation.
  let stagedArchive = build </> "sdist" </> archiveName
  stagedPath <- verifyFile stagedArchive archiveHash
  require "Cabal source archive must resolve to its staging path" (stagedPath == stagedArchive)
  rawPlan <- Bytes.readFile planPath
  plan <- either fail pure (decodePlan rawPlan)
  require "Install plan must use GHC 9.10.3" (compilerId plan == "ghc-9.10.3")
  (demoLib, demoExe, exe, api, client, internal) <-
    checkPlan plan stagedArchive version archiveHash apiDescriptor clientDescriptor
  let store = cabal </> "store" </> (compilerId plan ++ "-" ++ compilerAbi plan)
      executable = output </> demo
      installed = [store </> unitId unit </> "share" </> fixturePath | unit <- [demoLib, demoExe]]
  mapM_ (verifyReceipt store plan . unitId) [demoLib, demoExe, api, client, internal]
  binary <- verifyBinary (store </> unitId demoExe) exe
  binHash <- sha256 <$> Bytes.readFile binary
  void (verifyFile executable binHash)
  putStrLn ("sec-edgar-api@rev:0 Cabal SHA-256 " ++ show apiDescriptor)
  putStrLn ("sec-edgar-client@rev:0 Cabal SHA-256 " ++ show clientDescriptor)

  verifyPlanControls work rawPlan stagedArchive version archiveHash apiDescriptor clientDescriptor
  noReceipt
  verifySmoke work path stackRoot executable (work </> terminalSource </> "ci/terminal-smoke.sh") installed fixtures
  reportPlan <- either fail pure (eitherDecodeStrict' rawPlan)
  pure (object
    ["revision" .= revision, "archive" .= archiveName, "sha256" .= show archiveHash,
     "index-state" .= indexState, "plan" .= normalize work reportPlan,
     "binary-sha256" .= show binHash, "fixture-sha256" .= show (sha256 fixtures),
     "terminal" .= ("passed" :: String),
     "lifecycle" .= ("bounded EOF, peer exit and cleanup after callback failure and timeout" :: String),
     "summary" .= ("both recorded rows in source order, redirected stdout, exit 0" :: String),
     "empty-fixture" .= ("--summary produced no output, exit 0" :: String),
     "invalid-fixture" .= ("browser and --summary reported invalid JSON on stderr, exit 1" :: String),
     "missing-fixture" .= ("browser and --summary reported missing file on stderr, exit 1" :: String)])

archiveMember :: FilePath -> FilePath -> FilePath -> String -> FilePath -> FilePath -> IO FilePath
archiveMember root work archive prefix member filename = do
  pathEnv <- getEnv "PATH"
  let path = work </> filename
  withBinaryFile path WriteMode $ \handle ->
    withCreateProcess ((proc "tar" ["-xOzf", archive, prefix </> member])
      { std_out = UseHandle handle, env = Just [("PATH", pathEnv), ("LANG", "C.UTF-8")] }) $ \_ _ _ child -> do
        status <- waitForProcess child
        require ("Could not read " ++ member ++ " from the archive") (status == ExitSuccess)
  expected <- sha256 <$> Bytes.readFile (root </> member)
  void (verifyFile path expected)
  pure path

type LockEntry = (Maybe String, Maybe String)

readLock :: FilePath -> IO [LockEntry]
readLock lock = do
  decoded <- Yaml.decodeFileEither lock >>= either (fail . Yaml.prettyPrintParseException) pure
  either fail pure (parseEither parseLock decoded)
  where
    parseLock = withObject "Stack lock" $ \lockObject -> do
      records <- lockObject .: "packages"
      traverse (withObject "package pin" $ \entry -> do
        original <- entry .: "original"
        completed <- entry .: "completed"
        (,) <$> original .:? "hackage" <*> completed .:? "hackage") records

{-@
measure descriptorSelected :: Maybe a -> Bool
  descriptorSelected (Just record) = true
  descriptorSelected Nothing = false
@-}
{-@ selectDescriptor :: records:[String]
      -> {v:Maybe String | descriptorSelected v <=> len records == 1} @-}
selectDescriptor :: [String] -> Maybe String
selectDescriptor [record] = Just record
selectDescriptor (_ : _ : _) = Nothing
selectDescriptor [] = Nothing

descriptorPin :: [LockEntry] -> Release -> IO SHA256
descriptorPin entries lib = do
  let package = releaseName lib ++ "-" ++ releaseVersion lib
      completedPrefix = package ++ "@sha256:"
      records = [digest | (Just original, Just completed) <- entries,
                   original == package ++ "@rev:0",
                   Just digest <- [stripPrefix completedPrefix completed]]
  case selectDescriptor records of
    Just digestAndSize | (hex, ',':size) <- break (== ',') digestAndSize,
                         Just digest <- parseSHA256 hex, not (null size),
                         all (`elem` ['0'..'9']) size -> pure digest
    _ -> fail ("Expected one revision-zero Cabal descriptor for " ++ package ++ " in Stack lock")

-- Exercise the real lock and plan checks without solving, installing or
-- writing a receipt. The local file stands for the staged tarball only here.
offlineOrigins :: IO ()
offlineOrigins = do
  entries <- readLock "stack.yaml.lock"
  api <- descriptorPin entries apiRelease
  client <- descriptorPin entries clientRelease
  tmp <- getTemporaryDirectory >>= canonicalizePath
  bracket (mkdtemp (tmp </> "demo-origins-")) removePathForcibly $ \work -> withCurrentDirectory work $ do
    verifyLockControls api
    let archive = work </> "sample.tar.gz"
        bytes = "offline archive identity"
        digest = sha256 bytes
        version = "0.1.1.1"
        row :: String -> String -> String -> [String] -> Value
        row ident name component parents = object $
          [ "type" .= String "configured", "style" .= String "global"
          , "id" .= ident, "pkg-name" .= name, "component-name" .= component
          , "depends" .= parents, "exe-depends" .= ([] :: [String]) ] ++
          if name == demo then
            [ "pkg-version" .= version, "pkg-src-sha256" .= show digest
            , "pkg-src" .= object ["type" .= String "local-tar", "path" .= archive] ]
          else
            let (lib, pin) = if name == releaseName apiRelease then (apiRelease, api) else (clientRelease, client)
            in [ "pkg-version" .= releaseVersion lib, "pkg-src-sha256" .= show (releaseDigest lib)
               , "pkg-cabal-sha256" .= show pin
               , "pkg-src" .= object ["type" .= String "repo-tar",
                   "repo" .= object ["type" .= String "secure-repo", "uri" .= secureRepo]] ]
        plan = object
          [ "cabal-version" .= String "3.16.1.0", "compiler-id" .= String "ghc-9.10.3"
          , "compiler-abi" .= String "fixture", "arch" .= String "x86_64", "os" .= String "linux"
          , "install-plan" .=
            [ row "api" "sec-edgar-api" "lib" []
            , row "internal" "sec-edgar-client" "lib:client-internal" ["api"]
            , row "client" "sec-edgar-client" "lib" ["internal"]
            , row "library" demo "lib" ["api"]
            , row "browser" demo "exe:sec-edgar-demo" ["library","api","client"] ] ]
    Bytes.writeFile archive bytes
    verifyPlanControls work (Lazy.toStrict (encode plan)) archive version digest api client

noReceipt :: IO ()
noReceipt = do
  present <- doesPathExist (".ci" </> "installed.json")
  require "Premature installed success receipt" (not present)

verifyLockControls :: SHA256 -> IO ()
verifyLockControls descriptor = do
  let package = releaseName apiRelease ++ "-" ++ releaseVersion apiRelease
      entry rev digest = (Just (package ++ rev), Just (package ++ "@sha256:" ++ show digest ++ ",1"))
      correct = entry "@rev:0" descriptor
      wrongRevision = entry "@rev:1" (sha256 "other descriptor")
      check entries = descriptorPin entries apiRelease
      diagnostic = "Expected one revision-zero Cabal descriptor for " ++ package ++ " in Stack lock"
  forM_ [("O00", [correct]), ("O01", [wrongRevision, correct])] $ \(label, entries) -> do
    selected <- check entries
    require "Expected the matching revision-zero Cabal descriptor" (selected == descriptor)
    putStrLn (label ++ " selected revision zero")
  forM_ [("O02 missing", []), ("O03 duplicate", [correct, correct]), ("O04 wrong only", [wrongRevision])] $
    \(label, entries) -> rejectOrigin label diagnostic (void (check entries))

checkPlan :: Plan -> FilePath -> String -> SHA256 -> SHA256 -> SHA256
          -> IO (Unit, Unit, Component, Unit, Unit, Unit)
checkPlan plan archive version archiveHash apiDescriptor clientDescriptor = do
  let target name component = either fail pure (select plan name component)
      fromHackage lib unit descriptor =
        void (verifyOrigin unit (releaseVersion lib) (FromHackage secureRepo (releaseDigest lib) descriptor))
      fromArchive unit = void (verifyOrigin unit version (FromArchive archive archiveHash))
      needs edge component parent =
        require ("Missing dependency " ++ edge) (Set.member (unitId parent) (depends component))
  (lib, libComponent) <- target demo "lib"
  (exe, exeComponent) <- target demo ("exe:" ++ demo)
  (api, _) <- target (releaseName apiRelease) "lib"
  (client, clientComponent) <- target (releaseName clientRelease) "lib"
  (internal, internalComponent) <- target (releaseName clientRelease) "lib:client-internal"
  mapM_ fromArchive [lib, exe]
  fromHackage apiRelease api apiDescriptor
  forM_ [client, internal] $ \unit -> fromHackage clientRelease unit clientDescriptor
  needs "Demo library -> API" libComponent api
  needs "Demo executable -> library" exeComponent lib
  needs "Demo executable -> API" exeComponent api
  needs "Demo executable -> Client" exeComponent client
  needs "Client -> internal" clientComponent internal
  needs "internal -> API" internalComponent api
  pure (lib, exe, exeComponent, api, client, internal)

verifyPlanControls :: FilePath -> Bytes.ByteString -> FilePath -> String -> SHA256 -> SHA256 -> SHA256 -> IO ()
verifyPlanControls work rawPlan stagedArchive version archiveHash apiDescriptor clientDescriptor = do
  value <- either fail pure (eitherDecodeStrict' rawPlan)
  let substitute name update tree = case tree of
        Object fields -> Object (adjust "install-plan" (editRows name update) fields)
        _ -> tree
      editRows name update rows = case rows of
        Array items -> Array (fmap (editUnit name update) items)
        _ -> rows
      editUnit name update row = case row of
        Object fields | Keys.lookup "pkg-name" fields == Just (String name) -> Object (update fields)
        _ -> row
      check valueToVerify = do
        parsed <- either fail pure (decodePlan (Lazy.toStrict (encode valueToVerify)))
        checkPlan parsed stagedArchive version archiveHash apiDescriptor clientDescriptor
      adjust key update fields = maybe fields (\valueAtKey -> Keys.insert key (update valueAtKey) fields) (Keys.lookup key fields)
      fakeDigest = String (Text.pack (show (sha256 "different bytes")))
      alternate = work </> "alternate.tar.gz"
      movedArchive = adjust "pkg-src" (\source -> case source of
        Object fields -> Object (Keys.insert "path" (String (Text.pack alternate)) fields)
        _ -> source)
  copyFile stagedArchive alternate
  (lib, exe, _, api, client, internal) <- check value
  putStrLn "O05 accepted intact origins and dependencies"
  let refuse label diagnostic edited = do
        require ("No mutation for " ++ label) (edited /= value)
        rejectOrigin label diagnostic (void (check edited))
      -- Identify both ends by the selected unit IDs. Keep all units,
      -- digests and every other dependency unchanged.
      onUnit unit update fields
        | Keys.lookup "id" fields == Just (toJSON (unitId unit)) = update fields
        | otherwise = fields
      removeDependency ident (Array xs) = toJSON (filter (/= toJSON ident) (toList xs))
      removeDependency _ other = other
      edge label diagnostic package parent child =
        refuse label ("Missing dependency " ++ diagnostic)
          (substitute (Text.pack package)
            (onUnit parent (adjust "depends" (removeDependency (unitId child)))) value)
      clientConflict = "conflicting origins or revisions for " ++
        show (releaseName clientRelease, releaseVersion clientRelease)
  refuse "O06" "canonical path mismatch" (substitute (Text.pack demo) movedArchive value)
  refuse "O07" "source digest mismatch"
    (substitute (Text.pack demo) (Keys.insert "pkg-src-sha256" fakeDigest) value)
  refuse "O08" "descriptor digest mismatch"
    (substitute (Text.pack (releaseName apiRelease)) (Keys.insert "pkg-cabal-sha256" fakeDigest) value)
  edge "O09" "Client -> internal" "sec-edgar-client" client internal
  edge "O10" "internal -> API" "sec-edgar-client" internal api
  edge "O11" "Demo library -> API" demo lib api
  edge "O12" "Demo executable -> library" demo exe lib
  edge "O13" "Demo executable -> API" demo exe api
  edge "O14" "Demo executable -> Client" demo exe client
  refuse "API source" "source digest mismatch"
    (substitute "sec-edgar-api" (Keys.insert "pkg-src-sha256" fakeDigest) value)
  let otherRepo = object ["type" .= String "repo-tar",
        "repo" .= object ["type" .= String "secure-repo", "uri" .= String "https://example.invalid/"]]
  refuse "Client repository" "expected secure Hackage origin"
    (substitute "sec-edgar-client" (Keys.insert "pkg-src" otherRepo) value)
  -- A consistent substitution reaches verifyOrigin. Changing just one
  -- Client unit must fail earlier, when decodePlan compares package origins.
  forM_ [("source", "pkg-src-sha256"), ("descriptor", "pkg-cabal-sha256")] $ \(field, key) -> do
    let change = Keys.insert key fakeDigest
    refuse ("Client " ++ field) (field ++ " digest mismatch")
      (substitute "sec-edgar-client" change value)
    forM_ [("public", client), ("internal", internal)] $ \(label, unit) ->
      refuse (label ++ " " ++ field) clientConflict
        (substitute "sec-edgar-client" (onUnit unit change) value)
  void (check value)

rejectOrigin :: String -> String -> IO () -> IO ()
rejectOrigin label diagnostic action = do
  reject diagnostic action
  noReceipt
  putStrLn (label ++ " rejected with " ++ diagnostic ++ ", no installed receipt")

reject :: String -> IO () -> IO ()
reject diagnostic action = do
  outcome <- tryIOError action
  case outcome of
    Left err -> require ("Expected " ++ diagnostic ++ ", got " ++ ioeGetErrorString err)
      (diagnostic `isInfixOf` ioeGetErrorString err)
    Right () -> fail ("Expected verification failure: " ++ diagnostic)

verifySmoke :: FilePath -> String -> FilePath -> FilePath -> FilePath -> [FilePath] -> Bytes.ByteString -> IO ()
verifySmoke work path stackRoot executable script installed fixture = do
  let empty = work </> "empty"
      offline = [("HOME", work </> "home"), ("LANG", "C.UTF-8")]
      fixtureHash = sha256 fixture
      checkFixtures = forM_ installed $ \file -> do
        actual <- verifyFile file fixtureHash
        require "Installed fixture must resolve within its store unit" (actual == file)
      capture args = timeout (5 * 1000000) $
        readCreateProcessWithExitCode ((proc executable args) { cwd = Just empty, env = Just offline }) ""
      expectFailure args matches = do
        result <- capture args
        require ("Unexpected offline result for " ++ show args ++ ": " ++ show result) $ case result of
          Just (ExitFailure 1, "", err) -> matches err
          _ -> False
  createDirectory empty
  checkFixtures
  let terminal arg = runChecked empty (("PATH", path) : ("STACK_ROOT", stackRoot) : ("TMPDIR", work) : offline)
                       "bash" [script, arg]
  terminal "--self-test"
  terminal executable
  let noFilings = "{\"cik\":\"829224\",\"filings\":{\"recent\":{\
                  \\"accessionNumber\":[],\"form\":[],\"filingDate\":[],\"primaryDocument\":[]}}}"
  mapM_ (`Bytes.writeFile` noFilings) installed
  emptySummary <- capture ["--summary"]
  require ("Unexpected empty offline summary: " ++ show emptySummary)
    (emptySummary == Just (ExitSuccess, "", ""))
  putStrLn "Empty installed sample produced a successful empty summary"
  mapM_ (`Bytes.writeFile` "{") installed
  reject "file digest mismatch" checkFixtures
  forM_ [[], ["--summary"]] $ \args -> expectFailure args ("InvalidJson" `isInfixOf`)
  putStrLn "Malformed installed sample rejected by browser and --summary (empty stdout, exit 1)"
  mapM_ removeFile installed
  absent <- tryIOError checkFixtures
  require "Missing installed fixture must fail verification" (either isDoesNotExistError (const False) absent)
  forM_ [[], ["--summary"]] $ \args -> expectFailure args $ \err ->
    "does not exist" `isInfixOf` err && any (`isInfixOf` err) installed
  putStrLn "Browser and --summary reported missing fixtures/submissions.json on stderr (exit 1)"
  help <- capture ["--help"]
  case help of
    Just (ExitSuccess, out, "") | "sec-edgar-demo [--summary | --live CIK]\n" `isPrefixOf` out ->
      expectFailure ["--live", "829224", "extra"] (== out)
    _ -> fail ("Expected successful help with a missing fixture: " ++ show help)
  putStrLn "Help and malformed argv were independent of the installed fixture"

runChecked :: FilePath -> [(String, String)] -> FilePath -> [String] -> IO ()
runChecked dir environment command args =
  withCreateProcess ((proc command args) { cwd = Just dir, env = Just environment }) $ \_ _ _ child -> do
    status <- waitForProcess child
    require (unwords (command : args) ++ " failed with " ++ show status) (status == ExitSuccess)

normalize :: FilePath -> Value -> Value
normalize root value = case value of
  Object fields -> Object (fmap (normalize root) fields)
  Array values -> Array (fmap (normalize root) values)
  String str -> String (Text.replace (Text.pack root) "<work>" str)
  _ -> value
