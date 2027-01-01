{-# LANGUAGE OverloadedStrings #-}

module Main (main) where

import Control.Monad (forM_, unless)
import Data.Aeson (FromJSON(..), Value, eitherDecodeStrict, withObject, (.:))
import Data.Aeson.Types (Parser, parseEither)
import qualified Data.ByteString.Char8 as BS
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

traceStates :: Value -> Parser [State]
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

violation :: String -> Result -> IO [State]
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
main = withCompiledModel "ci/quint/DemoCli.qnt" $ \model -> do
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
