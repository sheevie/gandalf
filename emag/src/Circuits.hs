module Circuits where

-- reduced row echelon:
-- order correctly (assume order works)
-- scale the row to make the row 1
-- eliminate from the other rows by scaling adding this row
-- and weirdness with floating point

-- handling reorder:
-- choose suitable row
-- recurse

-- this picks biggest from leftmost first which might not be the best if we use a
-- smaller magnitude value earlier.

rRows :: [[Double]] -> [[Double]]
rRows a
  | length a <= 1 = a
  | otherwise =
      [a !! 0]
        ++ ( rRows 
               [reduceRow (firstCol $ a !! 0) (a !! 0) r | r  <- (drop 1 a)]
           )

firstCol :: [Double] -> Int
firstCol a
  | length a == 0 || a !! 0 /= 0 = 0
  | otherwise = 1 + (firstCol $ drop 1 a)

orderRows :: Int -> [[Double]] -> [[Double]]
orderRows col a =
  if length a == 0 || col >= (length $ a !! 0) then a else if v > 0 then [(a !! i)] ++ next else next
  where
    next = orderRows (col + 1) (if (v > 0 && (i /= -1)) then dropAt i a else a)
    (v, i) = bestRow col 0 a

bestRow :: Int -> Int -> [[Double]] -> (Double, Int)
bestRow col row a
  | row >= length a = (0, -1)
  | otherwise = max (abs $ a !! row !! col, row) (bestRow col (row + 1) a)

dropAt :: Int -> [a] -> [a]
dropAt i a = if i < 0 then a else l ++ drop 1 r where (l, r) = splitAt i a

reducedRow :: [[Double]] -> [[Double]]
reducedRow a = scaleRows (reduceRows 0 a)

reduceRows :: Int -> [[Double]] -> [[Double]]
reduceRows i a
  | i >= length a = a
  | otherwise = reduceRows (i + 1) [if i == j then ai else reduceRow i (a !! i) ai | (ai, j) <- zip a [0 ..]]

reduceRow :: Int -> [Double] -> [Double] -> [Double]
reduceRow i a b = [bi - ai * s | (ai, bi) <- zip a b] where s = b !! i / a !! i

scaleRows :: [[Double]] -> [[Double]]
scaleRows a = [scaleRow i ai | (ai, i) <- zip a [0 ..]]

scaleRow :: Int -> [Double] -> [Double]
scaleRow i a = [x / v | x <- a] where v = a !! i
