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
  sum
    [ ((f a) + (f b)) / 2 * dx
    | x <- [0 .. steps - 1],
      let a = (l + fromIntegral x * dx)
          b = (l + (fromIntegral x + 1) * dx)
    ]
  where
    dx = (r - l) / fromIntegral steps