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
  it "shows the selected filing's date and primary document" $ do
    result <- loadSample
    case result of
      Right (filing:_) -> filingDetails filing `shouldBe`
        ["10-K filed 2025-11-14","Accession 0000829224-25-000114",
         "https://www.sec.gov/Archives/edgar/data/829224/000082922425000114/sbux-20250928.htm"]
      _ -> expectationFailure "Expected a recorded filing"
  it "rejects a malformed response" $
    decodeSample "{" `shouldSatisfy` isLeft
