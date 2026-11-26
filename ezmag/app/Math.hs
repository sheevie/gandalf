module Math where

data Vec3 = Vec3
  { x :: Double,
    y :: Double,
    z :: Double
  }

add :: Vec3 -> Vec3 -> Vec3
add (Vec3 x y z) (Vec3 a b c) = Vec3 (x + a) (y + b) (z + c)
