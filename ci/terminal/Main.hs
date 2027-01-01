{-# LANGUAGE ForeignFunctionInterface #-}
{-# LANGUAGE OverloadedStrings #-}
{-# LANGUAGE TypeApplications #-}

module Main (main) where

import Control.Exception (bracket, finally, mask_, onException, try)
import Control.Monad (forM_, unless, void)
import qualified Data.ByteString as Bytes
import qualified Data.ByteString.Char8 as Char8
import Data.Char (toLower)
import Data.IORef (newIORef, readIORef, writeIORef)
import Data.List (isInfixOf)
import Foreign.C.Error (Errno(..), eIO, throwErrnoIfMinus1_)
import Foreign.C.Types (CInt(..))
import GHC.IO.Exception (ioe_errno)
import System.Directory
  ( canonicalizePath, createDirectory, doesFileExist, getTemporaryDirectory, listDirectory,
    removeDirectoryRecursive )
import System.Environment (getArgs, getEnvironment, getExecutablePath, lookupEnv)
import System.Exit (ExitCode(..), die, exitWith)
import System.IO (BufferMode(NoBuffering), Handle, hClose, hSetBuffering, hSetBinaryMode, stdout)
import System.IO.Error (catchIOError, ioeGetErrorString, tryIOError)
import System.Posix.IO
  ( OpenMode(ReadWrite, WriteOnly), closeFd, createPipe, defaultFileFlags, dupTo,
    fdToHandle, openFd, stdError, stdInput, stdOutput )
import System.Posix.Process (executeFile, getProcessID)
import System.Posix.Temp (mkdtemp)
import System.Posix.Terminal (getTerminalName, openPseudoTerminal)
import System.Posix.Types (ProcessID)
import System.Process (CreateProcess(env), proc)
import Verification.Process.Interactive (ChildTimeout, childInput, childOutput, communicate, withChild)

main :: IO ()
main = do
  args <- getArgs
  outcome <- tryIOError $ case args of
    ["--self-test"] -> checkLifecycle
    "--pty-child":slave:binary:rest -> ptyChild slave binary rest
    "--sink-child":sink:binary:rest -> sinkChild sink binary rest
    ["--peer", scenario] -> peer scenario
    [binary] -> canonicalizePath binary >>= checkDemo
    _ -> fail "Usage: terminal-smoke.sh BINARY | --self-test"
  either (die . ioeGetErrorString) pure outcome

require :: String -> Bool -> IO ()
require message ok = unless ok (fail message)

minimalEnv :: IO [(String, String)]
minimalEnv = do
  home <- lookupEnv "HOME"
  pure (("LANG", "C.UTF-8") : maybe [] (\path -> [("HOME", path)]) home)

capture :: FilePath -> [String] -> [(String, String)] -> IO (ExitCode, (Bytes.ByteString, Bytes.ByteString))
capture program args environment =
  withChild 5000000 (proc program args) {env = Just environment} (`communicate` Bytes.empty)

checkDemo :: FilePath -> IO ()
checkDemo binary = do
  environment <- minimalEnv
  self <- getExecutablePath
  (helpCode, (helpOut, helpErr)) <- capture binary ["--help"] environment
  require "Expected --help to describe --summary with clean stderr"
    (helpCode == ExitSuccess && "--summary" `Bytes.isInfixOf` helpOut && Bytes.null helpErr)
  forM_ [ ["--unknown"], ["--unknown", "829224"], ["--summary", "--live"]
        , ["--help", "--summary"], ["--live"], ["--live", "829224", "extra"]
        ] $ \args -> do
    (code, (out, err)) <- capture binary args environment
    require ("Unexpected usage result for " ++ show args ++ ": " ++ show (code, out, err))
      (code == ExitFailure 1 && Bytes.null out && err == helpOut)
  putStrLn "Malformed argument lists reported usage on stderr before live configuration"
  (summaryCode, (summary, summaryErr)) <- capture binary ["--summary"] environment
  let expected = "10-K 2025-11-14 0000829224-25-000114\n10-K 2024-11-20 0000829224-24-000057\n"
  require ("Unexpected redirected summary: " ++ show (summaryCode, summary, summaryErr))
    (summaryCode == ExitSuccess && summary == expected && Bytes.null summaryErr)
  putStrLn "Redirected --summary passed (both filings in SEC order, empty stderr)"

  forM_ ["--summary", "--help"] $ \option ->
    forM_ [("full", "space left on device"), ("closed", "broken pipe")] $ \(sink, diagnostic) -> do
      (code, (out, err)) <- capture self ["--sink-child", sink, binary, option] environment
      require ("Unexpected " ++ sink ++ " output result for " ++ option ++ ": " ++ show (code, out, err))
        (code == ExitFailure 1 && Bytes.null out && diagnostic `Bytes.isInfixOf` Char8.map toLower err)
  putStrLn "Redirected --summary and --help reported a full device and a closed pipe"

  let terminalEnv = ("TERM", "xterm-256color") : environment
      initial = "https://www.sec.gov/Archives/edgar/data/829224/000082922425000114/sbux-20250928.htm"
      first = "sbux-20250928.htm"
      second = "sbux-20240929.htm"
      checkKeys steps quit = do
        (code, (result, tailOutput)) <- terminal 15000000 terminalEnv binary [] (const (pure ())) $ \master -> do
          seen <- dialogue master initial steps
          case seen of
            Left missing -> pure (Left missing)
            Right () -> Bytes.hPut master quit >> pure (Right ())
        require ("Unexpected terminal completion: " ++ show (code, result, tailOutput))
          (code == ExitSuccess && result == Right ())
  checkKeys [("\ESC[B", second), ("\ESC[A", first)] "q"
  checkKeys [] "\ESC"
  checkSelectionFixtures terminalEnv binary
  forM_ [("invalid", environment, "Expected a numeric CIK"),
               ("--help", environment, "Expected a numeric CIK"),
               ("829224", environment, "Set SEC_USER_AGENT"),
               ("829224", ("SEC_USER_AGENT", " ") : environment, "Invalid SEC client configuration")] $
    \(cik, envForCall, diagnostic) -> do
      (code, (out, err)) <- capture binary ["--live", cik] envForCall
      require ("Unexpected live configuration result: " ++ show (code, out, err))
        (code == ExitFailure 1 && Bytes.null out && diagnostic `Bytes.isInfixOf` err)
  putStrLn "Terminal smoke passed (navigation, q/Esc and live-mode configuration)"

checkSelectionFixtures :: [(String, String)] -> FilePath -> IO ()
checkSelectionFixtures environment binary = do
  temporary <- getTemporaryDirectory
  bracket (mkdtemp (temporary ++ "/sec-edgar-selection-")) removeDirectoryRecursive $ \root -> do
    let fixtures = root ++ "/fixtures"
        fixture = fixtures ++ "/submissions.json"
        fixtureEnv = ("sec_edgar_demo_datadir", root) : environment
        replay recent expected absent = do
          Bytes.writeFile fixture ("{\"cik\":\"829224\",\"filings\":{\"recent\":" <> recent <> "}}")
          (code, ((), output)) <- terminal 5000000 fixtureEnv binary [] (const (pure ())) $ \master -> do
            seen <- awaitMarker master $ \screen -> do
              require ("Unexpected selection text: " ++ show screen)
                (not (any (`Bytes.isInfixOf` screen) absent))
              pure (all (`Bytes.isInfixOf` screen) expected)
            case seen of
              Left screen -> fail ("Terminal ended before selection markers: " ++ show (expected, screen))
              Right () -> Bytes.hPut master "q"
          require ("Unexpected fixture terminal completion: " ++ show (code, output))
            (code == ExitSuccess && not (any (`Bytes.isInfixOf` output) absent))
    createDirectory fixtures
    replay "{\"accessionNumber\":[],\"form\":[],\"filingDate\":[],\"primaryDocument\":[]}"
      ["No recent filings."] ["Accession ", "Primary document unavailable", "https://"]
    replay ("{\"accessionNumber\":[\"0000829224-25-000114\"],\"form\":[\"10-K\"],"
      <> "\"filingDate\":[\"2025-11-14\"],\"primaryDocument\":[\"\"]}")
      ["10-K filed 2025-11-14", "Accession 0000829224-25-000114", "Primary document unavailable"]
      ["No recent filings.", "https://", "sbux-20250928.htm", "sbux-20240929.htm"]
  putStrLn "Terminal fixture selection passed (empty rows and missing primary document)"

sinkChild :: String -> FilePath -> [String] -> IO ()
sinkChild sink binary args = do
  fd <- case sink of
    "full" -> openFd "/dev/full" WriteOnly defaultFileFlags
    "closed" -> do
      (reader, writer) <- createPipe
      closeFd reader
      pure writer
    _ -> fail "Unknown output sink"
  void (dupTo fd stdOutput) `finally` closeFd fd
  environment <- getEnvironment
  executeFile binary False args (Just environment)

ptyChild :: FilePath -> FilePath -> [String] -> IO ()
ptyChild slave binary args = do
  fd <- openFd slave ReadWrite defaultFileFlags
  pid <- getProcessID
  -- The parent holds its slave open until this handshake. The replacement
  -- process keeps the PID and group that the shared helper is already watching.
  hSetBuffering stdout NoBuffering
  print pid
  mapM_ (void . dupTo fd) [stdInput, stdOutput, stdError] `finally` closeFd fd
  environment <- getEnvironment
  executeFile binary False args (Just environment)

foreign import ccall unsafe "sec_demo_terminal_size"
  sizeTerminal :: CInt -> IO CInt

openTerminal :: IO (Handle, Handle, FilePath)
openTerminal = mask_ $ do
  (masterFd, slaveFd) <- openPseudoTerminal
  let closePair = closeFd masterFd `finally` closeFd slaveFd
  name <- (throwErrnoIfMinus1_ "setting PTY size" (sizeTerminal (fromIntegral slaveFd))
            >> getTerminalName slaveFd) `onException` closePair
  master <- fdToHandle masterFd `onException` closePair
  slave <- fdToHandle slaveFd `onException` (hClose master `finally` closeFd slaveFd)
  (hSetBinaryMode master True >> hSetBuffering master NoBuffering)
    `onException` (hClose master `finally` hClose slave)
  pure (master, slave, name)

terminal :: Int -> [(String, String)] -> FilePath -> [String] -> (ProcessID -> IO ())
         -> (Handle -> IO a) -> IO (ExitCode, (a, Bytes.ByteString))
terminal budget environment binary args started runDialogue =
  bracket openTerminal (\(master, slave, _) -> hClose master `finally` hClose slave) $ \(master, slave, name) -> do
    self <- getExecutablePath
    withChild budget (proc self ("--pty-child" : name : binary : args)) {env = Just environment} $ \pipes -> do
      ready <- Char8.hGetLine (childOutput pipes)
      case Char8.readInt ready of
        Just (pid, rest) | pid > 0 && Bytes.null rest -> started (fromIntegral pid)
        _ -> fail ("Unexpected PTY handshake: " ++ show ready)
      hClose (childInput pipes)
      hClose slave
      result <- runDialogue master
      output <- drain master
      pure (result, output)

readTerminal :: Handle -> IO Bytes.ByteString
readTerminal master = Bytes.hGetSome master 8192 `catchIOError` \err ->
  -- Linux reports EIO once the last slave closes and queued bytes drain.
  let Errno eio = eIO in if ioe_errno err == Just eio then pure Bytes.empty else ioError err

keepTail :: Int -> Bytes.ByteString -> Bytes.ByteString
keepTail count bytes = Bytes.drop (Bytes.length bytes - count) bytes

-- Both dialogues retain the same bounded tail between reads. The child
-- deadline bounds the wait when the peer neither exits nor draws a marker.
awaitMarker :: Handle -> (Bytes.ByteString -> IO Bool) -> IO (Either Bytes.ByteString ())
awaitMarker master check = go Bytes.empty
  where
    go previous = do
      chunk <- readTerminal master
      let output = previous <> chunk
      ready <- check output
      if ready then pure (Right ())
      else if Bytes.null chunk
        then pure (Left output)
        else go (keepTail 1800 output)

awaitText :: Handle -> Bytes.ByteString -> IO (Either String ())
awaitText master marker = do
  seen <- awaitMarker master (pure . Bytes.isInfixOf marker)
  pure $ case seen of
    Left output -> Left ("Terminal ended before " ++ show marker ++ ": " ++ show output)
    Right () -> Right ()

dialogue :: Handle -> Bytes.ByteString -> [(Bytes.ByteString, Bytes.ByteString)] -> IO (Either String ())
dialogue master marker steps = do
  ready <- awaitText master marker
  case (ready, steps) of
    (Right (), (key, next):rest) -> Bytes.hPut master key >> dialogue master next rest
    _ -> pure ready

drain :: Handle -> IO Bytes.ByteString
drain master = go Bytes.empty
  where
    go previous = do
      chunk <- readTerminal master
      if Bytes.null chunk then pure previous else go (keepTail 1800 (previous <> chunk))

checkLifecycle :: IO ()
checkLifecycle = do
  self <- getExecutablePath
  environment <- minimalEnv
  let expectEnded mode expectedCode checkTranscript = do
        (code, (seen, _)) <- terminal 5000000 environment self ["--peer", mode] (const (pure ())) $
          \master -> awaitText master "missing-marker"
        let reportsTranscript message =
              all (`isInfixOf` message) ["Terminal ended before", "missing-marker"]
                && checkTranscript message
        require ("Unexpected " ++ mode ++ " PTY result: " ++ show (code, seen))
          (code == expectedCode && either reportsTranscript (const False) seen)
  expectEnded "missing" ExitSuccess $ \message ->
    "different screen" `isInfixOf` message && not ("discarded prefix" `isInfixOf` message)
  expectEnded "early" (ExitFailure 17) ("early diagnostic" `isInfixOf`)

  (status, (ready, terminalOutput)) <-
    terminal 5000000 environment self ["--peer", "finish"] (const (pure ())) $ \master -> do
      seen <- awaitText master "ready"
      case seen of
        Right () -> Bytes.hPut master "quit\n"
        Left failure -> fail failure
      pure seen
  require "Expected shutdown marker and exit 0"
    (status == ExitSuccess && ready == Right () && "stopped" `Bytes.isInfixOf` terminalOutput)
  let blocked budget started action =
        terminal budget environment self ["--peer", "blocked"] started $ \master -> do
          awaitText master "ready" >>= either fail pure
          action master
      checkCleanup label run = do
        before <- length <$> listDirectory "/proc/self/fd"
        child <- newIORef Nothing
        _ <- run (writeIORef child . Just)
        pid <- readIORef child >>= maybe (fail "Expected the blocked child to launch") pure
        alive <- doesFileExist ("/proc/" ++ show pid ++ "/status")
        after <- length <$> listDirectory "/proc/self/fd"
        require (label ++ " did not reap the child or leaked a descriptor")
          (not alive && before == after)
  checkCleanup "Callback failure" $ \started -> do
    let diagnostic = "intentional callback failure"
    outcome <- tryIOError $ blocked 5000000 started $ \_ -> fail diagnostic
    require "Expected the terminal callback failure to propagate"
      (either ((== diagnostic) . ioeGetErrorString) (const False) outcome)
  checkCleanup "Read timeout" $ \started -> do
    readySeen <- newIORef False
    outcome <- try @ChildTimeout $ blocked 2000000 started $ \master -> do
      writeIORef readySeen True
      awaitText master "never-shown"
    emitted <- readIORef readySeen
    require "Expected a bounded wait after the unresponsive terminal became ready"
      (emitted && either (const True) (const False) outcome)
  putStrLn "PTY lifecycle checks passed (bounded EOF diagnostics, early exit, controlled shutdown, callback and timeout cleanup)"

peer :: String -> IO ()
peer scenario = do
  hSetBuffering stdout NoBuffering
  case scenario of
    "missing" -> do
      putStrLn "discarded prefix"
      putStrLn (replicate 4096 '.')
      putStrLn "different screen"
    "early" -> putStrLn "early diagnostic" >> exitWith (ExitFailure 17)
    "blocked" -> putStrLn "ready" >> void getLine
    "finish" -> do
      putStrLn "ready"
      getLine >>= require "Expected quit input" . (== "quit")
      putStrLn "stopped"
    _ -> fail "Unknown fixture"
