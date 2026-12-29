-- ============================================================================
-- FRAMEZERO BRIDGE v2.1 — DADOS OFICIAIS DE LEONIDA (GTA VI)
-- 112 Landmarks reais · 6 Hospitais nomeados · 45 Climas nativos GTA VI
-- ============================================================================
framezero = framezero or {}

framezero.LeonidaData = {
    Hospitals = {
        { name = 'Adams-Olsen Medical Center',    region = 'Ambrosia',  x = -2958.1, y =  4498.4, z = 12.0 },
        { name = 'Capri Regional Medical Center', region = 'Capri',     x = -6876.5, y =  -123.4, z = 12.0 },
        { name = 'Donald West Medical Center',    region = 'Belville',  x = -1418.0, y =  2873.2, z = 12.0 },
        { name = 'Hamilton Private Health Clinic',region = 'Key Lento', x = -2004.1, y = -5189.8, z = 12.0 },
        { name = 'St. Vitus Medical Center',      region = 'Vice City', x =  1036.6, y =  2105.6, z = 12.0 },
        { name = 'Wellbeing Medical Center',      region = 'Rockridge', x = -1176.5, y =  1070.5, z = 12.0 },
    },

    Weathers = {
        'am_highpressure', 'am_highpressure_cool', 'am_clear', 'am_clear_cool', 'am_sunny',
        'am_scattered_clouds', 'am_clouds', 'am_mixed', 'am_mixed_heavy', 'am_overcast_light',
        'am_overcast_bright', 'am_overcast', 'am_haze', 'am_haze_cool', 'am_veryhaze',
        'am_misty', 'am_patchymist', 'am_fog', 'am_veryfoggy', 'am_seafog',
        'am_drizzle', 'am_shower', 'am_heavyshowera', 'am_heavyshowerb', 'am_rain',
        'am_heavyrain', 'am_convection', 'am_thunder', 'am_thunder_lightning', 'am_thunder_storm',
        'am_tropical_storm', 'am_hurricane', 'sandstorm', 'highpressure', 'sunny',
        'misty', 'fog', 'clouds', 'overcastdark', 'drizzle', 'rain', 'thunder',
        'thunderstorm', 'hurricane', 'shower',
    },

    Landmarks = {
        fuel      = { { -3162, 6973 }, { -3634, 746 }, { -2698, 4179 }, { -6234, -763 }, { -3280, -2993 }, { -1305, 994 }, { -1558, -65 }, { -6378, -6400 }, { 171, 4021 }, { -2151, -5219 }, { -304, 4202 }, { -4836, -3389 }, { -5756, 6618 }, { -2568, -3617 }, { 1628, 130 } },
        customs   = { { -870, 973 }, { -2244, 288 } },
        stores    = { { 1731, 956 }, { 1690, 473 }, { -4930, -3430 }, { 1781, 658 }, { -5154, -3197 }, { -1993, -5345 }, { 1612, 114 }, { -1565, -91 }, { -1007, 1497 }, { -1077, 1240 }, { -617, 1916 }, { -1061, 1421 }, { -942, 1545 }, { 1598, 605 }, { -1124, 6475 }, { -3997, 2124 }, { -3713, 6971 }, { -3611, 8027 }, { -2594, -3152 }, { -428, 1636 }, { -659, 1210 }, { -400, 1255 }, { 1781, 1392 }, { -6360, -6458 }, { -284, 159 }, { -1275, -713 }, { -1390, 836 } },
        guns      = { { -1812, -2463 }, { -6760, -94 }, { -6345, 3367 }, { -1252, 642 }, { -6411, -6345 }, { -3162, 6954 } },
        cars      = { { -1606, -1873 }, { -1987, -2339 }, { -1632, -1751 }, { -6320, 276 }, { -562, 1467 } },
        banks     = { { -1393, 2792 }, { -6935, 282 }, { 1707, 1361 }, { -526, -293 }, { -6883, 461 }, { -2694, -6148 }, { 1704, 58 }, { 1506, 1812 }, { -945, -1088 }, { 1751, 1309 }, { 1630, 37 }, { -1112, -1462 }, { -1210, -128 } },
        clothes   = { { -4921, -3382 }, { -437, 1696 }, { 1593, 548 }, { 1752, 1265 }, { 1707, 1094 }, { -6852, 234 }, { -1260, 1118 }, { -6747, 4031 }, { -1274, 2882 }, { -1680, -2092 }, { -210, 2235 } },
        hospitals = { { -2958, 4498 }, { -6876, -123 }, { -1418, 2873 }, { -1176, 1071 }, { 1037, 2106 }, { -1716, -2289 }, { -2004, -5190 } },
        police    = { { -2839, 4266 }, { -1452, 2861 }, { -7042, 193 }, { -2646, -3531 }, { 144, 4021 }, { 1495, 400 }, { 1383, 2579 }, { -1253, -1412 }, { -4989, -3376 } },
        barbers   = { { -6715, -112 }, { -2573, -3556 }, { -1133, 6472 }, { -1011, 1363 }, { -1216, 89 }, { 1681, 486 }, { -1194, -1742 } },
        tattoos   = { { -6390, 3633 }, { 1687, 420 }, { 1775, 1028 }, { -379, 1840 }, { -1216, 678 } },
        pawn      = { { -2640, -6252 }, { 1775, 1035 }, { 1588, 606 }, { -1119, 1320 }, { -1448, -606 }, { -660, 1163 } },
    },
}

exports('GetLeonidaData', function() return framezero.LeonidaData end)
exports('GetWeathers', function() return framezero.LeonidaData.Weathers end)
exports('GetHospitals', function() return framezero.LeonidaData.Hospitals end)
exports('GetLandmarks', function(kind)
    return kind and framezero.LeonidaData.Landmarks[kind] or framezero.LeonidaData.Landmarks
end)
