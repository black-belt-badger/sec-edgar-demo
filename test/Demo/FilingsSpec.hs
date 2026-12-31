{-# LANGUAGE OverloadedStrings #-}
module Demo.FilingsSpec (spec) where

import Data.Either (isLeft)
import Demo.Filings (decodeSample, filingDetails, filingSummary, loadSample)
import SEC.Edgar (accession)
import Test.Hspec

spec :: Spec
spec = describe "EDGAR submissions" $ do
  it "loads both packaged filings in SEC order" $ do
    result <- loadSample
    fmap (map accession) result `shouldBe` Right ["0000829224-25-000114","0000829224-24-000057"]
  it "summarizes each filing with its form, filing date and accession" $ do
    result <- loadSample
    fmap (map filingSummary) result `shouldBe` Right
      [ "10-K 2025-11-14 0000829224-25-000114"
      , "10-K 2024-11-20 0000829224-24-000057"
      ]
  it "shows each recorded filing's own details in selection order" $ do
    result <- loadSample
    fmap (map filingDetails) result `shouldBe` Right
      [ ["10-K filed 2025-11-14", "Accession 0000829224-25-000114",
         "https://www.sec.gov/Archives/edgar/data/829224/000082922425000114/sbux-20250928.htm"]
      , ["10-K filed 2024-11-20", "Accession 0000829224-24-000057",
         "https://www.sec.gov/Archives/edgar/data/829224/000082922424000057/sbux-20240929.htm"]
      ]
  it "keeps the document detail row when no primary URL is available" $ do
    let sample = "{\"cik\":\"829224\",\"filings\":{\"recent\":{\
                 \\"accessionNumber\":[\"0000829224-25-000114\"],\
                 \\"form\":[\"10-K\"],\"filingDate\":[\"2025-11-14\"],\
                 \\"primaryDocument\":[\"\"]}}}"
    fmap (map filingDetails) (decodeSample sample) `shouldBe` Right
      [["10-K filed 2025-11-14", "Accession 0000829224-25-000114",
        "Primary document unavailable"]]
  it "shows the filer's archive URL for a legacy ownership filing" $ do
    let sample = "{\"cik\":\"829224\",\"filings\":{\"recent\":{\
                 \\"accessionNumber\":[\"0000017283-01-000271\"],\
                 \\"form\":[\"SC 13G/A\"],\"filingDate\":[\"2001-02-12\"],\
                 \\"primaryDocument\":[\"0001.txt\"]}}}"
    fmap (map filingDetails) (decodeSample sample) `shouldBe` Right
      [["SC 13G/A filed 2001-02-12", "Accession 0000017283-01-000271",
        "https://www.sec.gov/Archives/edgar/data/17283/000001728301000271/0000017283-01-000271-0001.txt"]]
  it "rejects a malformed response" $
    decodeSample "{" `shouldSatisfy` isLeft
  it "accepts a submissions response with no recent filings" $ do
    let sample = "{\"cik\":\"829224\",\"filings\":{\"recent\":{\
                 \\"accessionNumber\":[],\"form\":[],\"filingDate\":[],\"primaryDocument\":[]}}}"
    fmap (map filingSummary) (decodeSample sample) `shouldBe` Right []
