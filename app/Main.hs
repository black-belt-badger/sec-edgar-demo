{-# LANGUAGE OverloadedStrings #-}
module Main (main) where

import Brick
import Brick.Widgets.Border (borderWithLabel)
import qualified Brick.Widgets.List as L
import Control.Monad (void)
import qualified Data.Text as T
import qualified Data.Text.Encoding as T
import qualified Data.Text.IO as TIO
import qualified Data.Vector as Vec
import Demo.Filings (filingDetails, filingSummary, loadSample)
import qualified Graphics.Vty as V
import SEC.Edgar (Filing, accession, filedOn, form, parseCik, renderCik)
import qualified SEC.Edgar.Client as Client
import SEC.Edgar.Operations (prepareSubmissions)
import System.Environment (getArgs, lookupEnv)
import System.Exit (die)
import System.IO (BufferMode(NoBuffering), hSetBuffering, stdout)
import System.IO.Error (catchIOError)

data Mode = Recorded | Summary | Help | Live String | Usage

{-@
measure modeArity :: Mode -> Int
  modeArity Recorded = 0
  modeArity Summary = 1
  modeArity Help = 1
  modeArity (Live value) = 2
  modeArity Usage = -1
@-}

{-@ classifyArgs :: args:[String] -> {mode:Mode |
      (modeArity mode == 0 <=> len args == 0)
      && (modeArity mode >= 0 => modeArity mode == len args)} @-}
classifyArgs :: [String] -> Mode
classifyArgs [] = Recorded
classifyArgs ["--summary"] = Summary
classifyArgs ["--help"] = Help
classifyArgs ["--live", value] = Live value
classifyArgs _ = Usage

main :: IO ()
main = getArgs >>= run . classifyArgs
  where
    sample = loadSample >>= either die pure
    run Recorded = sample >>= browse "Starbucks · recorded sample"
    run Summary = do
      rows <- sample
      writeOutput (mapM_ (TIO.putStrLn . filingSummary) rows)
    run Help = writeOutput (putStrLn usage)
    run (Live value) = do
      cik <- maybe (die "Expected a numeric CIK of up to ten digits.") pure (parseCik (T.pack value))
      agent <- lookupEnv "SEC_USER_AGENT" >>= maybe (die "Set SEC_USER_AGENT to your organization and contact email.") pure
      client <- Client.newClient (T.encodeUtf8 (T.pack agent)) >>= either (const (die "Invalid SEC client configuration.")) pure
      Client.execute client (prepareSubmissions cik) >>= either (const (die "SEC submissions request failed.")) (browse ("Live · CIK " <> renderCik cik))
    run Usage = die usage
    usage = "sec-edgar-demo [--summary | --live CIK]\n"
         <> "  Default     Browse recorded filings offline.\n"
         <> "  --summary   Print recorded filings offline (form, date, accession).\n"
         <> "  --live CIK  Browse recent filings using SEC_USER_AGENT."

-- Catch a broken pipe before the runtime treats it as successful exit.
-- An interrupt must not leave buffered output for shutdown to retry.
writeOutput :: IO () -> IO ()
writeOutput write = catchIOError (hSetBuffering stdout NoBuffering >> write) (die . show)

browse :: T.Text -> [Filing] -> IO ()
browse title filings = void $ defaultMain app (L.list () (Vec.fromList filings) 1)
  where
    app = App
      { appDraw = \rows -> [padAll 1 $ vBox
          [ txt ("SEC EDGAR · " <> title)
          , borderWithLabel (str " Recent filings ") $ L.renderList entry True rows
          , case L.listSelectedElement rows of
              Nothing -> str "No recent filings."
              Just (_, filing) -> vBox (map txtWrap (filingDetails filing))
          , str "Up/Down: select filing    q: quit"
          ]]
      , appChooseCursor = neverShowCursor
      , appHandleEvent = handle
      , appStartEvent = pure ()
      , appAttrMap = const $ attrMap V.defAttr [(L.listSelectedFocusedAttr, V.withStyle V.defAttr V.reverseVideo)]
      }
    entry _ f = txt (T.pack (show (filedOn f)) <> "   " <> form f <> "   " <> accession f)

handle :: BrickEvent () () -> EventM () (L.List () Filing) ()
handle (VtyEvent (V.EvKey (V.KChar 'q') [])) = halt
handle (VtyEvent (V.EvKey V.KEsc [])) = halt
handle (VtyEvent ev) = L.handleListEvent ev
handle _ = pure ()
