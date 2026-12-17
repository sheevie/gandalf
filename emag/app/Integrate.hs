module Integrate where

import Vec3 (Vec3)

type Bounds = (Double, Double)

type Quad a = [(a, Double)]

midpointQuad :: Int -> Bounds -> Quad Double
midpointQuad steps (l, r) =
  [ ( l + (fromIntegral i + 0.5) * dx,
      dx
    )
  | i <- [0 .. steps - 1]
  ]
  where
    dx = (r - l) / fromIntegral steps

trapezoidQuad :: Int -> Bounds -> Quad Double
trapezoidQuad steps (l, r) =
  [ ( l + fromIntegral i * dx,
      (if i == 0 || i == steps then 0.5 else 1) * dx
    )
  | i <- [0 .. steps]
  ]
  where
    dx = (r - l) / fromIntegral steps

cylindricalJacobian :: (Double, Double, Double) -> Double
cylindricalJacobian (r, _, _) = r

productQuad :: Quad a -> Quad b -> Quad (a, b)
productQuad qa qb = [((a, b), wa * wb) | (a, wa) <- qa, (b, wb) <- qb]

mapPoints :: (a -> b) -> Quad a -> Quad b
mapPoints f q = [(f x, w) | (x, w) <- q]

mapWeights :: (a -> Double) -> Quad a -> Quad a
mapWeights f q = [(x, f x * w) | (x, w) <- q]

integrate :: Quad a -> (a -> Double) -> Double
integrate q f = sum [f x * w | (x, w) <- q]