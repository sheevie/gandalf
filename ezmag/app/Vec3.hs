module Vec3 where

import Prelude hiding (map, sum, zipWith)

data Vec3 = Vec3
  { x :: Double,
    y :: Double,
    z :: Double
  }
  deriving (Show, Eq)

map :: (Double -> Double) -> Vec3 -> Vec3
map f (Vec3 x' y' z') = Vec3 (f x') (f y') (f z')

zipWith :: (Double -> Double -> Double) -> Vec3 -> Vec3 -> Vec3
zipWith f a b = Vec3 (f (x a) (x b)) (f (y a) (y b)) (f (z a) (z b))

add :: Vec3 -> Vec3 -> Vec3
add = zipWith (+)

sub :: Vec3 -> Vec3 -> Vec3
sub = zipWith (-)

divide :: Vec3 -> Vec3 -> Vec3
divide = zipWith (/)

mul :: Vec3 -> Vec3 -> Vec3
mul = zipWith (*)

scale :: Double -> Vec3 -> Vec3
scale s = map (* s)

sum :: Vec3 -> Double
sum v = x v + y v + z v

dot :: Vec3 -> Vec3 -> Double
dot a b = sum (mul a b)

magnitudeSq :: Vec3 -> Double
magnitudeSq v = dot v v

magnitude :: Vec3 -> Double
magnitude = sqrt . magnitudeSq

normalize :: Vec3 -> Vec3
normalize v = scale (1 / magnitude v) v