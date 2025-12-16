module Day01.Code where

import Data.List (foldl')
import Data.Maybe (mapMaybe)
import System.IO (readFile)
import Text.Read (readMaybe)

data Direction  
    = LeftDir
    | RightDir
    deriving (Eq, Show)

toDirection :: Char -> Maybe Direction
toDirection 'L' = Just LeftDir
toDirection 'R' = Just RightDir
toDirection _   = Nothing

parseLine :: String -> Maybe (Direction, Int)
parseLine []        = Nothing
parseLine (l:ls) = do
    dir  <- toDirection l
    dist <- readMaybe ls
    pure (dir, dist)

readInput :: String -> IO [(Direction, Int)]
readInput input = do
    content    <- readFile input
    let lines' = lines content
    pure $ mapMaybe parseLine lines'

data State
    = State {
        position   :: Int, 
        zero_count :: Int
    } deriving (Eq, Show)

initialState :: State
initialState = 
    State {
        position = 50,
        zero_count = 0
    }

updateState1 :: State -> Direction -> Int -> State
updateState1 state dir dist =
    let newPosition =
            case dir of
                LeftDir  -> (position state - dist) `mod` 100
                RightDir -> (position state + dist) `mod` 100
        newZeroCount =
            if newPosition == 0
                then zero_count state + 1
                else zero_count state
  in
        State {
            position   = newPosition,
            zero_count = newZeroCount
        }

response1 :: [(Direction, Int)] -> IO ()
response1 input = do
    let finalState = 
            foldl' (\state (dir, dist) -> updateState1 state dir dist) initialState input

    putStrLn $ "Response: " ++ show (zero_count finalState)

updateState2 :: State -> Direction -> Int -> State
updateState2 state dir dist = 
    case dir of
        LeftDir  ->
            let newPosition = (position state - dist) `mod` 100
                newZeroCount = ((-position state) `mod` 100 + dist) `div` 100
            in
                State {
                    position   = newPosition,
                    zero_count = zero_count state + newZeroCount
                }
        RightDir -> 
            let newPosition = (position state + dist) `mod` 100
                newZeroCount = (position state + dist) `div` 100
            in
                State {
                    position   = newPosition,
                    zero_count = zero_count state + newZeroCount
                }

response2 :: [(Direction, Int)] -> IO ()
response2 input = do
    let finalState = 
            foldl' (\state (dir, dist) -> updateState2 state dir dist) initialState input

    putStrLn $ "Response: " ++ show (zero_count finalState)

main :: IO ()
main = do
    testInput <- readInput "src/Day01/test.txt"
    input <- readInput "src/Day01/input.txt"

    response1 testInput
    response1 input

    response2 testInput
    response2 input
