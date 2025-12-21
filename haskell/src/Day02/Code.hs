module Day02.Code where

import Data.Maybe (mapMaybe)
import System.IO (readFile)
import Text.Read (readMaybe)
import Data.List.Split (splitOn)


import Numeric.Natural (Natural)

data RangeIDS = RangeIDS {
    min :: Natural,
    max :: Natural
} deriving (Eq, Show)

splitID :: String -> Maybe (String, String)
splitID [] = Nothing
splitID id = do
    let size = length id
        firstPart = take (size `div` 2) id
        secondPart = drop (size `div` 2) id
    return (firstPart, secondPart)

simpleSequenceIsValid :: Natural -> Bool
simpleSequenceIsValid id = do
    let strID = (show id)

    case splitID strID of
        Nothing -> False
        Just (r, l) -> r == l

listBetween :: RangeIDS -> [Natural]
listBetween (RangeIDS min max) = [min .. max]

filter1 :: [Natural] -> [Natural]
filter1 = filter simpleSequenceIsValid

response1 :: [RangeIDS] -> IO ()
response1 input = do
    let listElem = map listBetween input
        invalidList = map filter1 listElem
        total = map sum invalidList
    putStrLn $ "Response: " ++ show (sum total)

divID :: Natural -> Natural -> Natural -> Natural -> Bool
divID r l division count = 
    case count of
        0 -> r == 0
        1 -> r == l
        otherwise -> do
            let newL = r `mod` (10 ^ division)
                newR = r `div` (10 ^ division)
            if newL == l
                then divID newR l division (count - 1)
                else False

mutipleSplitID :: Natural -> Natural -> Natural -> Bool
mutipleSplitID id idLen division = 
    case division of
        0 -> False
        otherwise -> do
            if idLen `mod` division == 0 && divID id (id `mod` (10 ^ division)) division (idLen `div` division)
                then True
                else mutipleSplitID id idLen (division - 1)

mutipleSequenceIsValid :: Natural -> Bool
mutipleSequenceIsValid id =
    let idLen = fromIntegral (length (show id))
    in mutipleSplitID id idLen (idLen `div` 2)

filter2 :: [Natural] -> [Natural]
filter2 = filter mutipleSequenceIsValid

response2 :: [RangeIDS] -> IO ()
response2 input = do
    let listElem = map listBetween input
        invalidList = map filter2 listElem
        total = map sum invalidList
    putStrLn $ "Response: " ++ show (sum total)

parseID :: String -> Maybe RangeIDS
parseID ids = do
    (a:b:_) <- pure (splitOn "-" ids)
    x <- readMaybe a
    y <- readMaybe b
    pure (RangeIDS x y)

readInput :: String -> IO [RangeIDS]
readInput input = do
    content    <- readFile input
    let elems = splitOn "," content
    return (mapMaybe parseID elems)

main :: IO ()
main = do
    testInput <- readInput "src/Day02/test.txt"
    input <- readInput "src/Day02/input.txt"

    response1 testInput
    response1 input

    response2 testInput
    response2 input