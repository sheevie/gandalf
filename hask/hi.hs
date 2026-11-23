main :: IO ()

coulombConstant = 8.99e9

coulomb q1 q2 r = coulombConstant * q1 * q2 / r ** 2

main = putStrLn $ (show $ coulomb 1 3 4) ++ " charge"