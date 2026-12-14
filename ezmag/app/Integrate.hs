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
    inner = sum [f (l + i * dx) | i <- [1 .. st - 1]]

type Quadrature = [(Double, Double)]

midpointSamples :: Double -> Double -> Int -> Quadrature
midpointSamples l r steps =
  [ ( l + fromIntegral i * dx,
      dx
    )
  | i <- [0 .. steps - 1]
  ]
  where
    dx = (r - l) / fromIntegral steps

trapezoidSamples :: Double -> Double -> Int -> Quadrature
trapezoidSamples l r steps =
  [ ( l + fromIntegral i * dx,
      (if i == 0 || i == steps then 0.5 else 1) * dx
    )
  | i <- [0 .. steps]
  ]
  where
    dx = (r - l) / fromIntegral steps

integrate :: (Double -> Double) -> Quadrature -> Double
integrate f samples = sum [f x * w | (x, w) <- samples]
