extension DayStage {
    func east() {
        // Stars sit above the movie. Keep both postal flights clear.
        add(.stars, 310, 76, 81, 34, .stars, 1)
        add(.stars, 643, 13, 73, 21, .stars, 1)
        add(.stars, 914, 27, 76, 37, .stars, 1)
        add(.stars, 1243, 23, 38, 32, .stars, 1)
        add(.stars, 1400, 92, 89, 38, .stars, 0.91)
        pool(628, 216, 620, 291, 0.71, .sunset, 0xffb757)
        jewel(779, 183, 16)

        // Smithy, then lanterns in three houses along the high path.
        lamp(25, 225, 14, 19)
        lamp(109, 236, 15, 21)
        lamp(226, 403, 22, 33)
        pool(101, 532, 95, 60, 0.81, .oven, 0xff5916)
        pool(134, 554, 254, 117, 0.37, .oven)
        window(304, 309, 31, 20, 5, 3, 1, .room(0))
        window(386, 312, 33, 19, 6, 3, 1, .room(2))
        window(504, 363, 28, 16, 3, 4, 1, .room(4))
        window(589, 400, 17, 15, 1, 2, 1, .room(5))

        // Bath house and the lit glass conservatory beyond the chimney.
        window(1024, 266, 51, 27, -8, 5, 2, .room(3))
        window(1107, 271, 37, 27, 5, 4, 2, .room(3))
        window(1167, 315, 54, 26, -5, 6, 2, .room(1))
        window(1238, 310, 43, 31, 5, 4, 2, .room(1))
        window(1239, 376, 62, 46, 4, 6, 3, .room(4))
        window(1141, 409, 39, 32, -1, 4, 3, .room(4))
        window(989, 409, 13, 43, 0, 1, 3, .room(5))
        window(1012, 435, 13, 35, 0, 1, 3, .room(5))
        window(887, 414, 57, 16, -2, 4, 1, .room(2))
        jewel(1139, 211, 20)
        pool(1399, 314, 183, 177, 0.48, .room(5), 0xffda6c)
        lamp(965, 410, 29, 32)
        lamp(1121, 400, 29, 32)
        pool(1043, 486, 294, 126, 0.31)
        pool(844, 514, 112, 38, 0.34)

        // Teahouse, pier and the broken highlights beneath the two main lamps.
        lamp(1521, 421, 30, 35)
        lamp(1571, 433, 25, 33)
        lamp(1709, 402, 25, 39)
        window(1621, 389, 44, 16, -4, 3, 1, .room(0))
        pool(1618, 506, 232, 158, 0.29)
        water(598, 516, 24, 37, .room(5))
        water(837, 573, 78, 56)
        water(964, 586, 39, 76)
        water(1036, 593, 45, 76, .street, 0x83d3fc)
        water(1118, 590, 45, 74)
        water(1266, 586, 83, 72, .room(4))
        mist(617, 499, 244)
        mist(1124, 556, 420)
        fireflies([(337, 478), (462, 437), (565, 504), (703, 487), (795, 462), (985, 555),
                   (1155, 519), (1301, 465), (1361, 518), (1420, 484)])
    }
}
