module Main where

import qualified Day01.Code as Day01
import qualified Day02.Code as Day02

main :: IO ()
main = do
    putStrLn $ "Day01:"
    Day01.main
    putStrLn $ "Day02:"
    Day02.main
