module Circuits where

-- reduced row echelon:
-- order correctly (assume order works)
-- scale the row to make the row 1
-- eliminate from the other rows by scaling adding this row
-- and weirdness with floating point

reducedRow :: [[Double]] -> [[Double]]
reducedRow a = scaleRows (reduceRows 0 a)


reduceRows :: Int -> [[Double]] -> [[Double]]
reduceRows i a 
    | i >= length a = a
    | otherwise = reduceRows (i + 1) [if i == j then ai else reduceRow i (a !! i) ai | (ai, j) <- zip a [0..]]

reduceRow :: Int -> [Double] -> [Double] -> [Double]
reduceRow i a b = [bi - ai * s | (ai, bi) <- zip a b] where s = b !! i / a !! i 

scaleRows :: [[Double]] -> [[Double]]
scaleRows a = [scaleRow i ai | (ai, i) <- zip a [0..]]

scaleRow :: Int -> [Double] -> [Double]
scaleRow i a = [x / v | x <- a] where v = a !! i


