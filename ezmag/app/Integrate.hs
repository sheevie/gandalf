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

cylinder :: (RealFloat a) => a -> a -> a
cylinder r h =
  let sideArea = 2 * pi * r * h
      topArea = pi * r ^ 2
   in sideArea + 2 * topArea

oneTrapezoid :: Double -> Double -> Double -> Double
oneTrapezoid l r w = ((l + r) / 2) * w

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