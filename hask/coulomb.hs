main :: IO ()

data Vector3 = Vector3
  { x :: Float,
    y :: Float,
    z :: Float
  }

data Charge = Charge
  { position :: Vector3,
    magnitude :: Float
  }

coulomb q1 q2 r = coulombConstant * q1 * q2 / r ** 2

add :: Vector3 -> Vector3 -> Vector3
add (Vector3 ax ay az) (Vector3 bx by bz) = Vector3 (ax + bx) (ay + by) (az + bz)

force :: Charge -> Charge -> Vector3
force (Charge (Vector3 ax ay az) ma) (Charge (Vector3 bx by bz) mb) =
  Vector3
    (coulomb ma mb (ax - bx))
    (coulomb ma mb (ay - by))
    (coulomb ma mb (az - bz))

fieldForce :: Charge -> [Charge] -> Vector3
fieldForce testCharge charges = foldl1 add [force testCharge c | c <- charges]

coulombConstant = 8.99e9

main = putStrLn $ (show $ coulomb 1 3 4) ++ " charge"