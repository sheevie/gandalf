module Main where

import Integrate (integrate, trapezoidQuad)
import Quads (surfaceSphere)
import Test.Hspec (describe, hspec, it, shouldBe, shouldSatisfy)
import Vec3 (Vec3 (Vec3), add)

near :: Double -> Double -> Bool
near a b = abs (a - b) < 1e-2

main :: IO ()
main = hspec $ do
  describe "Vec3.add" $
    it "adds two vectors" $
      add (Vec3 1 2 3) (Vec3 4 5 6) `shouldBe` Vec3 5 7 9
  describe "surfaceSphere" $
    it "calculates surface area" $
      integrate (surfaceSphere (trapezoidQuad 100) 2.0) (const 1)
        `shouldSatisfy` (near  (4 * pi * (2 ** 2)))
