{-# LANGUAGE OverloadedStrings #-}

import Brillo

art :: Picture
art = Pictures
    [ Rotate angle
        (Translate 100 0
            (Color cyan (ThickCircle 60 1.5)))
    | angle <- [0, 15 .. 345]
    ]

main :: IO ()
main = display
    (InWindow "stuff" (2000, 2000) (100, 100))
    black art
