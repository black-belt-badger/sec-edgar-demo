{-# LANGUAGE OverloadedStrings #-}
module Demo.Filings (loadSample, decodeSample, filingDetails) where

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

filingDetails :: Filing -> [Text]
filingDetails f =
  [ form f <> " filed " <> T.pack (show (filedOn f))
  , "Accession " <> accession f
  , maybe "Primary document unavailable" id (documentUrl f)
  ]
