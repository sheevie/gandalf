module Math where

import Vec3 (Vec3 (Vec3))

type ScalarField = Vec3 -> Double

type VectorField = Vec3 -> Vec3

type R1 = Double -> Double

data Cylindrical = Cylindrical Double Double Double
  deriving (Show, Eq)

data Spherical = Spherical Double Double Double
  deriving (Show, Eq)

data Cartesian = Cartesian Double Double Double
  deriving (Show, Eq)

cylToCart :: Cylindrical -> Cartesian
cylToCart (Cylindrical r theta z) = Cartesian
  (r * sin theta) (r * cos theta) z

sphToCart :: Spherical -> Cartesian
sphToCart (Spherical r theta phi) = Cartesian
  (r * sin theta * cos phi) (r * sin theta * sin phi) (r * cos theta)

cartAsVec :: Cartesian -> Vec3
cartAsVec (Cartesian x y z) = Vec3 x y z

cylAsVec :: Cylindrical -> Vec3
cylAsVec p = cartAsVec (cylToCart p)

sphAsVec :: Spherical -> Vec3
sphAsVec p = cartAsVec (sphToCart p)