using Toybox.Lang;

// Sizes and centers of the pictures. Written by tools/make_art.js.
module Art {
    const HALF = 227;
    const HUB = 8;
    const PIN = 4;
    const DATE_X = 169;
    const DATE_Y = -10;
    // Half of each hand's outline: [half width, distance from the center], tail to tip
    const HOUR = [[3.4, -22], [11, 22], [0.7, 106]] as Lang.Array;
    const MINUTE = [[2.2, -28], [5.6, 18], [0.6, 201]] as Lang.Array;
    const SECOND = [[1.2, -13], [1.2, 8], [0.6, 41]] as Lang.Array;
}
