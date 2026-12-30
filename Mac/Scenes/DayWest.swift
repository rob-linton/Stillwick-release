extension DayStage {
    func west() {
        add(.stars, 350, 72, 95, 41, .stars, 1)
        // Leave the lane on both sides of the windmill free of stars.
        add(.stars, 753, 23, 94, 36, .stars, 1)
        add(.stars, 827, 130, 57, 27, .stars, 0.8)
        add(.stars, 1125, 20, 70, 31, .stars, 1)
        add(.stars, 1465, 23, 77, 36, .stars, 1)
        pool(1175, 208, 518, 297, 0.71, .sunset, 0xffb757)
        jewel(1015, 169, 11)
        jewel(1291, 136, 7)

        // Clocksmith, side street and the light in the post tower.
        lamp(204, 403, 13, 18)
        lamp(229, 409, 12, 15)
        lamp(250, 412, 12, 15)
        lamp(328, 392, 17, 20)
        pool(252, 469, 155, 74, 0.34)
        window(171, 323, 37, 40, 4, 3, 3, .street)
        pool(190, 341, 185, 175, 0.49)
        pool(102, 519, 270, 170, 0.27)
        window(413, 106, 35, 34, -7, 3, 3, .room(5))
        window(453, 105, 35, 30, 0, 3, 3, .room(5))
        window(495, 106, 32, 34, 6, 3, 3, .room(5))
        pool(416, 272, 74, 126, 0.44, .street, 0x32f7e6)

        // Red letter office and veranda.
        window(519, 289, 37, 22, 5, 3, 2, .room(2))
        window(538, 273, 58, 20, 8, 4, 1, .room(2))
        window(371, 371, 24, 40, -6, 3, 3, .room(4))
        window(402, 365, 30, 41, -8, 3, 3, .room(4))
        window(461, 393, 21, 40, 1, 2, 3, .room(1))
        window(493, 395, 29, 39, 1, 3, 3, .room(1))
        window(566, 395, 22, 36, 1, 3, 3, .room(0))
        window(597, 398, 20, 34, 1, 3, 3, .room(0))
        lamp(452, 378, 38, 37)
        lamp(555, 376, 22, 24)
        lamp(661, 387, 22, 24)
        lamp(742, 405, 26, 28)
        pool(612, 476, 347, 127, 0.27)

        // The depot clock and the stone lamps illuminating the steps.
        pool(1045, 285, 33, 33, 0.62)
        window(815, 384, 22, 21, 0, 2, 2, .street)
        window(1032, 465, 32, 18, 0, 2, 2, .street)
        pool(975, 553, 224, 113, 0.29)
        window(1479, 369, 26, 18, 2, 2, 2, .room(3))
        lamp(1676, 341, 19, 14, .oven)
        pool(1672, 493, 212, 279, 0.34, .oven)
        water(1193, 582, 37, 40)
        water(1297, 583, 49, 63, .street, 0x91defe)
        water(1392, 575, 54, 70)
        water(1479, 553, 37, 41, .room(3))
        mist(1358, 566, 363)
        fireflies([(322, 529), (387, 439), (547, 506), (796, 440), (924, 427), (1082, 521),
                   (1213, 565), (1349, 543), (1447, 561), (1512, 491)])
    }
}
