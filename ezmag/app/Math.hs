module Math where

newtype Vec = Vec {unVec :: [Double]}
  deriving (Show, Eq)

sumVec :: Vec -> Double
sumVec = sum . unVec

zipVec :: (Double -> Double -> Double) -> Vec -> Vec -> Vec
zipVec f (Vec a) (Vec b) = Vec (zipWith f a b)

addVec :: Vec -> Vec -> Vec
addVec = zipVec (+)

mulVec :: Vec -> Vec -> Vec
mulVec = zipVec (*)

dotVec :: Vec -> Vec -> Double
dotVec a b = sumVec (mulVec a b)

scaleVec :: Double -> Vec -> Vec
scaleVec s = Vec . map (* s) . unVec

magVec :: Vec -> Double
magVec v = sqrt (dotVec v v)

dirVec :: Vec -> Vec
dirVec  v = scaleVec (magVec v) v

data Vec3 = Vec3
  { x :: Double,
    y :: Double,
    z :: Double
  }
  deriving (Show)

vec3AsVec :: Vec3 -> Vec
vec3AsVec v = Vec ([x v, y v, z v])

zipVec3 :: (Double -> Double -> Double) -> Vec3 -> Vec3 -> Vec3
zipVec3 f a b = Vec3 (f (x a) (x b)) (f (y a) (y b)) (f (z a) (z b))

add :: Vec3 -> Vec3 -> Vec3
add = zipVec3 (+)

sub :: Vec3 -> Vec3 -> Vec3
sub = zipVec3 (-)

divide :: Vec3 -> Vec3 -> Vec3
divide = zipVec3 (/)

mul :: Vec3 -> Vec3 -> Vec3
mul = zipVec3 (*)

scale :: Double -> Vec3 -> Vec3
scale s v = Vec3 (s * x v) (s * y v) (s * z v)

sumVec3 :: Vec3 -> Double
sumVec3 v = x v + y v + z v

dot :: Vec3 -> Vec3 -> Double
dot a b = sumVec3 (mul a b)

len :: Vec3 -> Double
len v = sqrt (sumVec3 (mul v v))

cross :: Vec3 -> Vec3 -> Vec3
cross a b = Vec3 (y a * z b - z a * y b) (x b * z a - x a * z b) (x a * y b - y a * x b)