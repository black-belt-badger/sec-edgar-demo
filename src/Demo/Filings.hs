{-# LANGUAGE OverloadedStrings #-}
module Demo.Filings (loadSample, decodeSample, filingSummary, filingDetails) where

import qualified Data.ByteString.Lazy as Bytes
import Data.Text (Text)
import qualified Data.Text as T
import Network.HTTP.Types.Status (status200)
import Paths_sec_edgar_demo (getDataFileName)
import SEC.Edgar (Filing, accession, documentUrl, filedOn, form, parseCik)
import SEC.Edgar.Operations (interpretResponse, prepareSubmissions)

loadSample :: IO (Either String [Filing])
loadSample = do
  path <- getDataFileName "fixtures/submissions.json"
  decodeSample <$> Bytes.readFile path

decodeSample :: Bytes.ByteString -> Either String [Filing]
decodeSample bytes = do
  cik <- maybe (Left "Invalid fixture CIK") Right (parseCik "829224")
  either (Left . show) Right (interpretResponse (prepareSubmissions cik) status200 bytes)

-- | One plain-text row for the offline --summary command.
filingSummary :: Filing -> Text
filingSummary f = T.unwords [form f, T.pack (show (filedOn f)), accession f]

filingDetails :: Filing -> [Text]
filingDetails f =
  [ form f <> " filed " <> T.pack (show (filedOn f))
  , "Accession " <> accession f
  , maybe "Primary document unavailable" id (documentUrl f)
  ]
