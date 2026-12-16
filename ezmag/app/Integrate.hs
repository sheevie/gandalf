module Integrate where

type Bounds = (Double, Double)

type Quadrature a = [(a, Double)]

midpointQuadrature :: Int -> Bounds -> Quadrature Double
midpointQuadrature steps (l, r) =
  [ ( l + (fromIntegral i + 0.5) * dx,
      dx
    )
  | i <- [0 .. steps - 1]
  ]
  where
    dx = (r - l) / fromIntegral steps

trapezoidQuadrature :: Int -> Bounds -> Quadrature Double
trapezoidQuadrature steps (l, r) =
  [ ( l + fromIntegral i * dx,
      (if i == 0 || i == steps then 0.5 else 1) * dx
    )
  | i <- [0 .. steps]
  ]
  where
    dx = (r - l) / fromIntegral steps

productQuadrature :: Quadrature a -> Quadrature b -> Quadrature (a, b)
productQuadrature qa qb = [((a, b), wa * wb) | (a, wa) <- qa, (b, wb) <- qb]

integrate :: Quadrature a -> (a -> Double) -> Double
integrate q f = sum [f x * w | (x, w) <- q]