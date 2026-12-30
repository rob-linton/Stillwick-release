extension DayStage {
    func market() {
        add(.stars, 857, 29, 95, 39, .stars, 1)
        add(.stars, 265, 79, 67, 45, .stars, 1)
        pool(936, 315, 630, 313, 0.73, .sunset, 0xffb757)

        // The bakery stays warm into the blue hour. One lamp under the awning
        // and another inside the counter catch the edges of the display.
        pool(126, 654, 424, 389, 0.34, .oven)
        pool(356, 731, 393, 189, 0.26)
        window(181, 476, 35, 132, 8, 2, 4, .oven, 0.68)
        lamp(68, 468, 21, 18, .oven)
        lamp(310, 456, 68, 73)
        lamp(389, 571, 13, 15, .oven)
        window(375, 582, 32, 62, 0, 2, 4, .oven, 0.64)

        // Clock tower, kitchen and stairs.
        window(456, 98, 41, 31, -16, 5, 2, .room(5))
        window(503, 99, 58, 29, 15, 7, 2, .room(5))
        window(358, 180, 50, 33, -15, 7, 2, .room(1))
        window(421, 176, 44, 22, 9, 6, 2, .room(1))
        window(492, 240, 56, 23, 10, 5, 1, .room(3))
        window(559, 310, 62, 33, 8, 6, 3, .room(0))
        window(647, 345, 32, 40, 6, 4, 3, .room(2))
        window(686, 455, 42, 32, 6, 5, 3, .room(4))
        lamp(542, 183, 15, 18)
        lamp(659, 197, 13, 17)
        lamp(543, 433, 17, 22)
        lamp(653, 445, 18, 22)
        pool(598, 523, 224, 98, 0.31)
        jewel(509, 488, 25)
        jewel(699, 519, 25)
        jewel(647, 59, 25)
        jewel(946, 206, 18)
        pool(901, 477, 166, 113, 0.18, .room(5))

        // Tree dining room and loft. The smith's hearth cools after work.
        window(1332, 75, 34, 25, 2, 4, 3, .room(4))
        lamp(1109, 251, 15, 20)
        lamp(1127, 240, 16, 20)
        lamp(1164, 229, 17, 21)
        lamp(1188, 220, 12, 16)
        pool(1244, 257, 162, 82, 0.35, .room(4))
        pool(1378, 291, 105, 332, 0.36, .street, 0x4ffff2)
        lamp(1394, 314, 16, 21)
        lamp(1424, 318, 12, 17)
        lamp(1510, 289, 19, 27)
        window(1452, 310, 39, 36, -9, 4, 3, .room(3))
        window(1519, 301, 34, 41, -7, 3, 3, .room(3))
        pool(1555, 722, 103, 63, 0.56, .oven, 0xff5818)
        pool(1503, 760, 272, 197, 0.24, .oven)

        window(975, 655, 17, 11, 0, 3, 1, .room(2))
        window(1010, 650, 19, 10, 0, 3, 1, .room(5))
        water(985, 728, 31, 67, .room(2))
        water(1024, 742, 28, 73, .room(5))
        water(1127, 781, 48, 98)
        water(1042, 793, 65, 123, .street, 0x84c8fe)
        mist(1062, 741, 321)
        fireflies([(496, 641), (568, 605), (665, 573), (863, 619), (980, 777),
                   (1011, 695), (1142, 739), (1203, 708), (1133, 818)])
    }
}
