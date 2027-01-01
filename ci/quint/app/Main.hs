{-# LANGUAGE OverloadedStrings #-}

module Main (main) where

import Control.Monad (forM_, unless)
import Data.Aeson (FromJSON(..), Value, eitherDecodeStrict, withObject, (.:))
import Data.Aeson.Types (Parser, parseEither)
import qualified Data.ByteString.Char8 as BS
import System.Environment (getArgs)
import System.Exit (ExitCode(..), die)
import Text.Printf (printf)
import Verification.Quint

data Observation = Observation [String] Int String [String]
  deriving (Eq, Show)

instance FromJSON Observation where
  parseJSON = withObject "observation" $ \obs ->
    Observation <$> obs .: "effects" <*> obs .: "exit" <*> obs .: "channel" <*> obs .: "values"

data State = State Int String Observation

instance FromJSON State where
  parseJSON = withObject "Demo CLI state" $ \state ->
    State <$> state .: "id" <*> state .: "phase" <*> state .: "obs"

traceStates :: FromJSON a => Value -> Parser [a]
traceStates = withObject "trace" $ \trace -> do
  counterexample <- trace .: "counterexample"
  entries <- counterexample .: "state" :: Parser [(Int, Value)]
  traverse (withObject "TLC state" (.: "s") . snd) entries

reject :: String -> Result -> IO a
reject name result =
  die (name ++ ": unexpected TLC result (" ++ show (exitCode result) ++ ")\n" ++ BS.unpack (diagnostics result))

check :: Model -> String -> [String] -> IO Result
check model stepName properties = do
  putStrLn ("Checking " ++ stepName ++ " against " ++ unwords properties)
  result <- runCheck model (Check "init" stepName properties ["-workers", "1", "-fp", "0", "-deadlock"])
  case coverage result of
    Just counts ->
      printf "%d states generated, %d distinct states found, %d states left on queue.\n"
        (generated counts) (distinct counts) (queued counts)
    Nothing -> reject stepName result
  pure result

violation :: FromJSON a => String -> Result -> IO [a]
violation invariant result = do
  let errors = filter ("Error:" `BS.isPrefixOf`) (BS.lines (diagnostics result))
  unless (exitCode result == ExitFailure 12 && errors ==
      [ BS.pack ("Error: Invariant " ++ invariant ++ " is violated.")
      , "Error: The behavior up to this point is:"
      ]) $
    reject invariant result
  bytes <- maybe (die ("Missing TLC trace for " ++ invariant)) pure (traceJSON result)
  either die pure (eitherDecodeStrict bytes >>= parseEither traceStates)

printObservation :: Int -> Observation -> IO ()
printObservation caseId (Observation effects status channel values) =
  printf "  D%02d effects %s exit %d channel %s values %s\n"
    caseId (show effects) status channel (show values)

controls :: [(String, Int, Observation)]
controls =
  [ ("wrongFlagStep", 10, Observation ["parse-cik", "lookup-user-agent"] 1 "stderr" ["Set SEC_USER_AGENT"])
  , ("extraArgStep", 14, Observation ["parse-cik", "lookup-user-agent"] 1 "stderr" ["Set SEC_USER_AGENT"])
  , ("agentFirstStep", 15, Observation ["lookup-user-agent"] 1 "stderr" ["Set SEC_USER_AGENT"])
  , ("earlySendStep", 17, Observation ["parse-cik", "send"] (-1) "boundary" ["unexercised offline"])
  , ("helpReadsStep", 8, Observation ["read-fixture"] 1 "stderr" ["fixtures/submissions.json: does not exist"])
  , ("sortRowsStep", 4, Observation ["read-fixture", "decode", "write"] 0 "stdout"
      ["10-K 2024-11-20 0000829224-24-000057", "10-K 2025-11-14 0000829224-25-000114"])
  , ("acceptMalformedStep", 2, Observation ["read-fixture", "decode"] (-1) "browser" [])
  , ("acceptMissingStep", 3, Observation ["read-fixture"] (-1) "browser" [])
  , ("swallowWriteStep", 20, Observation ["read-fixture", "decode", "write"] 0 "none" [])
  ]

main :: IO ()
main = getArgs >>= \args -> case args of
  [] -> checkCli
  ["--navigation-terminal"] -> checkNavigationTerminal
  ["--origins"] -> checkOrigins
  _ -> die "Usage: ci/check-quint.sh [--navigation-terminal|--origins]"

checkCli :: IO ()
checkCli = withCompiledModel "ci/quint/DemoCli.qnt" $ \model -> do
  let properties = ["exactObservations", "effectPrefixes", "protectedSend", "noEarlyResult"]
  result <- check model "step" properties
  unless (exitCode result == ExitSuccess && coverage result == Just (Coverage 84 84 0) &&
      "Model checking completed. No error has been found." `BS.isInfixOf` diagnostics result) $
    reject "exhaustion" result

  replay <- check model "step" (properties ++ ["noCompleteReplay"])
  states <- violation "noCompleteReplay" replay
  let finished = [(caseId, obs) | State caseId "done" obs <- states]
  unless (length states == 84 && map fst finished == [0..23]) $
    die "Incomplete Demo CLI case replay"
  putStrLn "Reached all 24 allowed Demo CLI observations (TLC exit 12, noCompleteReplay)"
  mapM_ (uncurry printObservation) finished

  forM_ controls $ \(stepName, expectedId, expectedObs) -> do
    faulty <- check model stepName ["exactObservations"]
    trace <- violation "exactObservations" faulty
    case reverse trace of
      State caseId "done" obs : _ | caseId == expectedId && obs == expectedObs -> do
        putStrLn ("Rejected " ++ stepName ++ " (TLC exit 12, exactObservations)")
        printObservation caseId obs
      _ -> reject (stepName ++ " terminal fingerprint") faulty
  putStrLn "All Demo CLI Quint checks passed"

data Frame = Frame String [String]
  deriving (Eq, Show)

instance FromJSON Frame where
  parseJSON = withObject "filing frame" $ \frame ->
    Frame <$> frame .: "row" <*> frame .: "lines"

data TerminalObservation = TerminalObservation
  { events :: [String]
  , frames :: [Frame]
  , marker :: String
  , recent :: [String]
  , outcome :: String
  , processExit :: Int
  , child :: String
  , owns :: [String]
  } deriving (Eq, Show)

instance FromJSON TerminalObservation where
  parseJSON = withObject "navigation or lifecycle observation" $ \obs ->
    TerminalObservation <$> obs .: "events" <*> obs .: "frames" <*> obs .: "marker"
      <*> obs .: "recent" <*> obs .: "outcome" <*> obs .: "exit" <*> obs .: "child" <*> obs .: "owns"

data TerminalState = TerminalState Int String TerminalObservation

instance FromJSON TerminalState where
  parseJSON = withObject "navigation or lifecycle state" $ \state ->
    TerminalState <$> state .: "id" <*> state .: "phase" <*> state .: "obs"

caseLabel :: Int -> String
caseLabel caseId
  | caseId < 4 = printf "N%02d" caseId
  | otherwise = printf "P%02d" (caseId - 4)

terminalControls :: [(String, Int, TerminalObservation -> TerminalObservation)]
terminalControls =
  [ ("staleDocumentStep", 0, mapFrames staleDocument)
  , ("missingLineStep", 0, mapFrames (editLines (take 2)))
  , ("fourthLineStep", 0, mapFrames (editLines (\detail -> detail ++ drop 2 detail)))
  , ("ignoredQuitStep", 0, \obs -> obs
      { events = events obs ++ ["Down"], frames = frames obs ++ take 1 (drop 1 (frames obs))
      , outcome = "", processExit = -1 })
  , ("unboundedEofStep", 4, \obs -> obs { recent = "discarded prefix" : recent obs })
  , ("lostExitStep", 5, \obs -> obs { processExit = 0 })
  , ("skipReadyStep", 6, \obs -> obs { events = filter (/= "ready") (events obs) })
  , ("callbackLeakStep", 7, \obs -> obs { owns = ["readers"] })
  , ("blockedPeerStep", 8, \obs -> obs { child = "alive" })
  , ("lostTimeoutStep", 8, \obs -> obs { outcome = "intentional callback failure" })
  ]
  where
    mapFrames change obs = obs { frames = map change (frames obs) }
    editLines change (Frame row detail) = Frame row (change detail)
    staleDocument frame@(Frame row _)
      | row == "2024" = editLines (\detail -> take 2 detail ++
          ["https://www.sec.gov/Archives/edgar/data/829224/000082922425000114/sbux-20250928.htm"]) frame
      | otherwise = frame

printTerminalObservation :: Int -> TerminalObservation -> IO ()
printTerminalObservation caseId obs = putStrLn ("  " ++ caseLabel caseId ++ " " ++ show obs)

checkNavigationTerminal :: IO ()
checkNavigationTerminal = withCompiledModel "ci/quint/DemoNavigationTerminal.qnt" $ \model -> do
  let properties = ["exactObservations", "eventPrefixes", "cleanupOrder"]
  result <- check model "step" properties
  unless (exitCode result == ExitSuccess && coverage result == Just (Coverage 59 59 0) &&
      "Model checking completed. No error has been found." `BS.isInfixOf` diagnostics result) $
    reject "navigation and terminal exhaustion" result

  replay <- check model "step" (properties ++ ["noCompleteReplay"])
  states <- violation "noCompleteReplay" replay
  let finished = [(caseId, obs) | TerminalState caseId "done" obs <- states]
  unless (length states == 59 && map fst finished == [0..8]) $
    die "Incomplete Demo navigation and terminal replay"
  putStrLn "Reached all 9 allowed Demo navigation and terminal observations (TLC exit 12, noCompleteReplay)"
  mapM_ (uncurry printTerminalObservation) finished

  forM_ terminalControls $ \(stepName, expectedId, mutate) -> do
    faulty <- check model stepName ["exactObservations"]
    trace <- violation "exactObservations" faulty
    case (lookup expectedId finished, reverse trace) of
      (Just allowed, TerminalState caseId "done" obs : _)
        | caseId == expectedId && obs == mutate allowed -> do
            putStrLn ("Rejected " ++ stepName ++ " (TLC exit 12, exactObservations)")
            printTerminalObservation caseId obs
      _ -> reject (stepName ++ " terminal fingerprint") faulty
  putStrLn "All Demo navigation and terminal Quint checks passed"

data OriginState = OriginState Int String deriving (Eq, Show)

instance FromJSON OriginState where
  parseJSON = withObject "origin decision" $ \state ->
    OriginState <$> state .: "id" <*> state .: "verdict"

checkOrigins :: IO ()
checkOrigins = withCompiledModel "ci/quint/DemoOrigins.qnt" $ \model -> do
  let expected =
        [ "revision zero", "revision zero", "no unique match", "no unique match", "no unique match"
        , "accepted plan", "archive path", "source digest", "descriptor digest"
        , "client-internal", "internal-api", "library-api", "browser-library", "browser-api", "browser-client" ]
      states = concat [ [OriginState i "pending", OriginState i answer] | (i, answer) <- zip [0..] expected ]
      mutations =
        [ ("singletonLock", 1, "no unique match"), ("assumeZero", 2, "revision zero")
        , ("chooseFirst", 3, "revision zero"), ("anyRevision", 1, "revision one")
        , ("fallbackRevision", 4, "revision one") ] ++
        zipWith (\name i -> (name, i, "accepted plan"))
          ["acceptPath", "acceptSource", "acceptDescriptor", "skipClientInternal", "skipInternalApi",
           "skipLibraryApi", "skipBrowserLibrary", "skipBrowserApi", "skipBrowserClient"] [6..14]
  result <- check model "step" ["exactOrigins"]
  unless (exitCode result == ExitSuccess && coverage result == Just (Coverage 30 30 0) &&
      "Model checking completed. No error has been found." `BS.isInfixOf` diagnostics result) $
    reject "origin exhaustion" result
  replay <- check model "step" ["exactOrigins", "noCompleteReplay"]
  observed <- violation "noCompleteReplay" replay
  unless (observed == states) $ reject "origin replay" replay
  forM_ (zip [0 :: Int ..] expected) $ \(i, answer) -> printf "  O%02d %s\n" i answer
  forM_ mutations $ \(name, i, answer) -> do
    faulty <- check model name ["exactOrigins"]
    trace <- violation "exactOrigins" faulty
    unless (trace == take (2*i+1) states ++ [OriginState i answer]) $
      reject (name ++ " origin fingerprint") faulty
    printf "Rejected %s (TLC exit 12, exactOrigins) O%02d %s\n" name i answer
  putStrLn "All 15 Demo origin observations passed"
