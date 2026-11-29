module Integrate where

rectangle :: (Double -> Double) -> Double -> Double -> Int -> Double
rectangle f l r steps =
  dx
    * sum
      [ f (l + (fromIntegral x + 0.5) * dx)
      | x <- [0 .. steps - 1]
      ]
  where
    dx = (r - l) / fromIntegral steps

trapezoid :: (Double -> Double) -> Double -> Double -> Int -> Double
trapezoid f l r steps =
  dx * ((f l + f r) / 2 + inner)
  where
    st = fromIntegral steps
    dx = (r - l) / st
    inner = sum [f (i * dx) | i <- [0 .. st - 1]]