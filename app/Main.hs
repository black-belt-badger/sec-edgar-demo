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
import System.IO (hFlush, stdout)

main :: IO ()
main = getArgs >>= run
  where
    sample = loadSample >>= either die pure
    run [] = sample >>= browse "Starbucks · recorded sample"
    run ["--summary"] = do
      sample >>= mapM_ (TIO.putStrLn . filingSummary)
      hFlush stdout
    run ["--help"] = putStrLn usage >> hFlush stdout
    run ["--live", value] = do
      cik <- maybe (die "Expected a numeric CIK of up to ten digits.") pure (parseCik (T.pack value))
      agent <- lookupEnv "SEC_USER_AGENT" >>= maybe (die "Set SEC_USER_AGENT to your organization and contact email.") pure
      client <- Client.newClient (T.encodeUtf8 (T.pack agent)) >>= either (const (die "Invalid SEC client configuration.")) pure
      Client.execute client (prepareSubmissions cik) >>= either (const (die "SEC submissions request failed.")) (browse ("Live · CIK " <> renderCik cik))
    run _ = die usage
    usage = "sec-edgar-demo [--summary | --live CIK]\n"
         <> "  Default     Browse recorded filings offline.\n"
         <> "  --summary   Print recorded filings offline (form, date, accession).\n"
         <> "  --live CIK  Browse recent filings using SEC_USER_AGENT."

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
