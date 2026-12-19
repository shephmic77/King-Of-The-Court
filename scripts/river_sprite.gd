extends Sprite3D

# One entire illustration per frame. The transparent margin under each sole
# is two source pixels. Rows run from rear through profile to front.
const SHEETS=[
	preload("res://assets/characters/ink_stance.png"),
	preload("res://assets/characters/ink_stride.png"),
	preload("res://assets/characters/ink_finish.png"),
	preload("res://assets/characters/ink_left.png"),
	preload("res://assets/characters/ink_beat.png"),
	preload("res://assets/characters/ink_flow.png"),
	preload("res://assets/characters/ink_lift.png"),
	preload("res://assets/characters/ink_east.png"),
	preload("res://assets/characters/ink_west.png"),
	preload("res://assets/characters/ink_passage.png"),
	preload("res://assets/characters/ink_push.png"),
	preload("res://assets/characters/ink_brake.png"),
	preload("res://assets/characters/ink_cut.png"),
	preload("res://assets/characters/ink_team.png"),
	preload("res://assets/characters/ink_run.png"),
	preload("res://assets/characters/ink_shot.png"),
	preload("res://assets/characters/ink_seq_diagonal.png"),
	preload("res://assets/characters/ink_seq_gather.png"),
	preload("res://assets/characters/ink_seq_finish.png"),
	preload("res://assets/characters/ink_seq_drive.png"),
	preload("res://assets/characters/ink_seq_rise.png"),
	preload("res://assets/characters/ink_seq_liftmore.png"),
	preload("res://assets/characters/ink_seq_stridefront.png"),
	preload("res://assets/characters/ink_seq_strideback.png"),
	preload("res://assets/characters/ink_collect.png"),
	preload("res://assets/characters/ink_pivot.png"),
	preload("res://assets/characters/ink_arcback.png"),
	preload("res://assets/characters/ink_arcfront.png"),
	preload("res://assets/characters/ink_load.png")]
const CELLS=[
	Rect2(12,17,293,283),Rect2(362,34,241,267),Rect2(694,10,206,291),Rect2(1010,12,219,289),
	Rect2(18,326,277,278),Rect2(369,348,230,261),Rect2(681,319,230,290),Rect2(1000,326,240,278),
	Rect2(29,633,282,285),Rect2(354,652,230,268),Rect2(646,629,267,287),Rect2(978,632,271,282),
	Rect2(22,951,295,288),Rect2(342,963,258,279),Rect2(659,947,258,294),Rect2(979,951,270,291),
	Rect2(23,11,264,300),Rect2(340,18,261,298),Rect2(663,8,256,296),Rect2(990,9,245,305),
	Rect2(40,322,249,290),Rect2(368,331,257,283),Rect2(678,320,262,273),Rect2(989,321,265,289),
	Rect2(24,625,285,289),Rect2(336,629,278,292),Rect2(668,623,268,294),Rect2(957,628,297,286),
	Rect2(26,937,287,301),Rect2(329,939,293,300),Rect2(649,935,289,297),Rect2(976,937,277,302),
	Rect2(66,61,199,246),Rect2(409,7,134,299),Rect2(671,3,196,303),Rect2(980,93,244,215),
	Rect2(62,373,190,232),Rect2(408,317,125,282),Rect2(665,314,211,287),Rect2(976,405,254,202),
	Rect2(76,673,178,235),Rect2(397,611,139,289),Rect2(665,603,205,306),Rect2(985,704,243,206),
	Rect2(50,986,210,256),Rect2(396,914,142,312),Rect2(651,909,226,330),Rect2(956,1006,286,232),
	Rect2(13,20,307,292),Rect2(352,12,223,293),Rect2(659,12,221,297),Rect2(914,22,320,266),
	Rect2(12,333,303,274),Rect2(353,326,248,275),Rect2(646,321,243,278),Rect2(908,333,337,266),
	Rect2(10,630,297,276),Rect2(343,629,258,265),Rect2(642,625,247,276),Rect2(900,634,346,269),
	Rect2(61,909,214,331),Rect2(351,914,235,325),Rect2(646,939,233,296),Rect2(905,956,339,279),
	Rect2(8,17,285,284),Rect2(329,74,336,225),Rect2(682,21,210,280),Rect2(927,34,324,267),
	Rect2(15,319,288,287),Rect2(299,371,366,232),Rect2(688,326,191,278),Rect2(929,346,325,260),
	Rect2(9,625,263,282),Rect2(290,670,386,237),Rect2(688,634,206,273),Rect2(923,650,330,258),
	Rect2(15,933,289,293),Rect2(302,983,359,239),Rect2(670,938,214,284),Rect2(907,966,350,256),
	Rect2(12,6,224,246),
	Rect2(270,31,233,220),
	Rect2(499,57,263,195),
	Rect2(772,15,209,237),
	Rect2(1018,9,211,244),
	Rect2(20,255,224,246),
	Rect2(255,277,236,224),
	Rect2(494,302,274,199),
	Rect2(768,256,214,245),
	Rect2(1023,255,218,246),
	Rect2(28,506,203,239),
	Rect2(272,511,226,234),
	Rect2(496,542,253,203),
	Rect2(753,502,244,231),
	Rect2(1004,528,243,217),
	Rect2(30,751,190,237),
	Rect2(254,764,263,224),
	Rect2(546,752,184,233),
	Rect2(761,750,236,234),
	Rect2(1036,752,169,239),
	Rect2(47,1010,175,240),
	Rect2(274,1006,178,241),
	Rect2(515,983,168,260),
	Rect2(755,984,181,258),
	Rect2(1003,1016,222,235),
	Rect2(12,13,275,285),
	Rect2(334,32,270,267),
	Rect2(658,23,240,275),
	Rect2(968,30,250,269),
	Rect2(13,338,261,276),
	Rect2(324,331,246,283),
	Rect2(644,310,240,305),
	Rect2(968,298,230,311),
	Rect2(30,621,247,312),
	Rect2(337,617,262,315),
	Rect2(664,623,244,299),
	Rect2(988,632,245,301),
	Rect2(28,945,269,288),
	Rect2(334,964,273,272),
	Rect2(636,973,286,264),
	Rect2(950,974,282,263),
	Rect2(39,13,204,236),
	Rect2(288,15,217,232),
	Rect2(560,15,201,224),
	Rect2(808,19,208,228),
	Rect2(1068,20,206,220),
	Rect2(1326,12,185,236),
	Rect2(18,272,225,235),
	Rect2(301,274,205,232),
	Rect2(561,267,199,233),
	Rect2(810,274,203,231),
	Rect2(1070,274,201,222),
	Rect2(1325,265,197,239),
	Rect2(13,525,221,234),
	Rect2(270,526,226,228),
	Rect2(517,520,225,237),
	Rect2(753,528,251,229),
	Rect2(1025,527,230,233),
	Rect2(1281,519,240,242),
	Rect2(21,782,220,230),
	Rect2(284,782,223,229),
	Rect2(532,778,216,229),
	Rect2(779,789,235,223),
	Rect2(1053,783,220,228),
	Rect2(1310,778,211,233),
	Rect2(46,10,227,246),
	Rect2(308,11,201,244),
	Rect2(554,8,197,235),
	Rect2(792,11,212,245),
	Rect2(1058,10,201,243),
	Rect2(1301,8,202,236),
	Rect2(19,270,245,242),
	Rect2(285,268,223,241),
	Rect2(541,266,210,226),
	Rect2(777,273,234,242),
	Rect2(1045,271,214,235),
	Rect2(1292,260,214,235),
	Rect2(15,523,257,233),
	Rect2(285,522,225,229),
	Rect2(539,519,219,225),
	Rect2(775,522,246,232),
	Rect2(1038,523,228,227),
	Rect2(1298,515,215,232),
	Rect2(14,773,247,241),
	Rect2(286,772,213,231),
	Rect2(539,768,218,245),
	Rect2(774,777,239,237),
	Rect2(1039,774,225,239),
	Rect2(1301,768,206,246),
	Rect2(36,13,274,299),
	Rect2(338,15,276,295),
	Rect2(643,17,287,295),
	Rect2(951,22,284,287),
	Rect2(28,330,274,290),
	Rect2(345,331,269,288),
	Rect2(664,330,266,289),
	Rect2(975,325,259,295),
	Rect2(49,636,253,295),
	Rect2(361,637,240,294),
	Rect2(642,636,252,296),
	Rect2(943,636,265,295),
	Rect2(18,952,294,293),
	Rect2(327,950,283,295),
	Rect2(632,952,276,293),
	Rect2(939,951,277,294),
	Rect2(9,18,207,207),
	Rect2(234,12,196,208),
	Rect2(454,16,200,208),
	Rect2(679,19,199,202),
	Rect2(8,241,196,199),
	Rect2(233,240,189,195),
	Rect2(450,242,194,200),
	Rect2(678,247,196,193),
	Rect2(13,460,211,199),
	Rect2(240,457,186,203),
	Rect2(452,461,199,199),
	Rect2(680,462,197,199),
	Rect2(13,683,200,204),
	Rect2(246,679,183,198),
	Rect2(459,683,194,198),
	Rect2(690,684,189,198),
	Rect2(13,898,180,207),
	Rect2(244,896,168,204),
	Rect2(460,897,176,208),
	Rect2(685,897,170,206),
	Rect2(9,1123,166,206),
	Rect2(235,1115,159,206),
	Rect2(460,1124,157,201),
	Rect2(680,1123,164,201),
	Rect2(8,1347,199,193),
	Rect2(242,1343,171,197),
	Rect2(449,1343,198,200),
	Rect2(684,1344,180,199),
	Rect2(14,1566,199,199),
	Rect2(242,1566,181,195),
	Rect2(458,1568,195,198),
	Rect2(686,1570,187,196),
	Rect2(14,10,232,245),
	Rect2(270,16,225,238),
	Rect2(518,38,263,216),
	Rect2(785,59,256,195),
	Rect2(1048,54,211,199),
	Rect2(1281,23,253,231),
	Rect2(10,261,224,247),
	Rect2(254,270,241,239),
	Rect2(495,291,270,216),
	Rect2(769,319,259,189),
	Rect2(1031,302,246,206),
	Rect2(1270,274,259,235),
	Rect2(15,518,236,238),
	Rect2(258,527,225,230),
	Rect2(494,546,275,210),
	Rect2(776,568,245,192),
	Rect2(1018,548,258,208),
	Rect2(1282,524,250,231),
	Rect2(12,773,232,243),
	Rect2(251,780,246,236),
	Rect2(501,798,261,218),
	Rect2(770,805,241,211),
	Rect2(1005,800,266,215),
	Rect2(1263,783,271,228),
	Rect2(3,40,287,201),
	Rect2(270,25,222,217),
	Rect2(515,14,214,229),
	Rect2(759,45,237,197),
	Rect2(1012,81,247,162),
	Rect2(1254,64,281,173),
	Rect2(2,281,281,208),
	Rect2(292,266,211,222),
	Rect2(520,259,230,230),
	Rect2(759,290,252,195),
	Rect2(1014,324,250,167),
	Rect2(1276,311,259,169),
	Rect2(7,524,231,224),
	Rect2(281,516,201,227),
	Rect2(511,512,209,233),
	Rect2(752,543,255,201),
	Rect2(1019,566,243,186),
	Rect2(1266,554,259,185),
	Rect2(24,784,239,223),
	Rect2(288,778,203,230),
	Rect2(500,773,251,233),
	Rect2(755,810,257,197),
	Rect2(1020,834,240,175),
	Rect2(1271,815,264,186),
	Rect2(12,12,223,245),
	Rect2(270,11,209,246),
	Rect2(518,10,244,249),
	Rect2(771,4,272,255),
	Rect2(1034,6,259,254),
	Rect2(1296,11,228,247),
	Rect2(12,272,234,233),
	Rect2(274,273,230,232),
	Rect2(525,271,239,234),
	Rect2(781,272,231,234),
	Rect2(1036,273,232,232),
	Rect2(1293,283,234,222),
	Rect2(2,526,250,218),
	Rect2(259,526,253,216),
	Rect2(503,526,265,218),
	Rect2(764,529,259,213),
	Rect2(1018,530,263,211),
	Rect2(1283,530,250,213),
	Rect2(3,776,255,233),
	Rect2(265,777,247,231),
	Rect2(499,775,271,232),
	Rect2(760,776,261,231),
	Rect2(1024,776,261,230),
	Rect2(1290,779,242,228),
	Rect2(61,9,157,245),
	Rect2(324,11,156,242),
	Rect2(578,11,161,242),
	Rect2(828,8,172,244),
	Rect2(1094,13,155,239),
	Rect2(1336,13,171,236),
	Rect2(24,271,207,237),
	Rect2(312,272,171,232),
	Rect2(557,270,194,235),
	Rect2(802,270,209,236),
	Rect2(1087,271,166,238),
	Rect2(1333,271,181,236),
	Rect2(27,525,210,234),
	Rect2(288,527,175,229),
	Rect2(542,525,187,234),
	Rect2(790,526,223,233),
	Rect2(1064,530,162,230),
	Rect2(1314,530,189,231),
	Rect2(43,776,173,240),
	Rect2(301,778,169,238),
	Rect2(558,775,166,234),
	Rect2(810,776,167,240),
	Rect2(1068,781,165,235),
	Rect2(1326,779,171,232),
	Rect2(53,43,165,203),
	Rect2(311,41,153,205),
	Rect2(570,34,146,211),
	Rect2(828,11,135,233),
	Rect2(1087,3,144,232),
	Rect2(1312,46,186,200),
	Rect2(43,301,172,201),
	Rect2(307,296,158,206),
	Rect2(562,286,156,216),
	Rect2(811,264,167,237),
	Rect2(1071,254,167,240),
	Rect2(1303,301,198,202),
	Rect2(51,557,170,201),
	Rect2(313,551,156,207),
	Rect2(574,543,158,215),
	Rect2(812,522,163,233),
	Rect2(1063,512,157,229),
	Rect2(1303,556,200,202),
	Rect2(51,814,171,200),
	Rect2(312,809,152,204),
	Rect2(573,801,142,212),
	Rect2(832,775,130,233),
	Rect2(1066,765,151,226),
	Rect2(1298,815,213,199),
	Rect2(41,18,157,231),
	Rect2(242,26,154,222),
	Rect2(435,23,160,225),
	Rect2(629,19,157,218),
	Rect2(812,17,162,234),
	Rect2(1012,23,153,225),
	Rect2(1199,26,153,217),
	Rect2(1390,19,141,227),
	Rect2(25,274,156,232),
	Rect2(216,283,154,219),
	Rect2(406,283,157,211),
	Rect2(587,271,168,214),
	Rect2(780,273,166,234),
	Rect2(975,279,162,219),
	Rect2(1174,282,154,215),
	Rect2(1361,277,145,221),
	Rect2(19,537,181,221),
	Rect2(219,542,147,211),
	Rect2(414,534,159,217),
	Rect2(606,526,148,197),
	Rect2(799,539,171,219),
	Rect2(999,542,143,216),
	Rect2(1177,539,162,219),
	Rect2(1372,536,156,217),
	Rect2(29,790,161,222),
	Rect2(230,796,146,213),
	Rect2(420,784,154,215),
	Rect2(607,782,152,183),
	Rect2(798,790,158,222),
	Rect2(993,797,151,214),
	Rect2(1181,792,165,200),
	Rect2(1376,793,147,213),
	Rect2(45,60,135,190),
	Rect2(238,59,128,191),
	Rect2(433,51,114,199),
	Rect2(624,44,106,206),
	Rect2(816,37,103,213),
	Rect2(1005,24,104,226),
	Rect2(1198,5,109,240),
	Rect2(1379,34,114,216),
	Rect2(35,316,135,190),
	Rect2(231,311,122,195),
	Rect2(424,305,119,201),
	Rect2(616,298,115,208),
	Rect2(810,290,112,216),
	Rect2(1005,281,107,225),
	Rect2(1196,260,116,241),
	Rect2(1379,289,118,217),
	Rect2(30,573,138,188),
	Rect2(236,567,122,194),
	Rect2(427,561,115,200),
	Rect2(619,553,110,208),
	Rect2(803,545,110,216),
	Rect2(997,539,107,221),
	Rect2(1181,519,113,237),
	Rect2(1373,547,123,212),
	Rect2(43,829,136,186),
	Rect2(243,825,114,190),
	Rect2(434,815,113,200),
	Rect2(623,805,117,210),
	Rect2(810,799,125,216),
	Rect2(998,792,130,219),
	Rect2(1189,771,127,231),
	Rect2(1375,800,127,215),
	Rect2(44,45,137,197),
	Rect2(238,44,130,197),
	Rect2(435,39,121,198),
	Rect2(622,28,131,208),
	Rect2(809,20,133,213),
	Rect2(989,18,142,205),
	Rect2(1174,7,151,214),
	Rect2(1366,27,146,206),
	Rect2(26,301,149,197),
	Rect2(241,300,128,194),
	Rect2(432,289,124,201),
	Rect2(611,278,129,209),
	Rect2(791,276,132,210),
	Rect2(984,274,143,205),
	Rect2(1176,264,145,211),
	Rect2(1370,282,143,206),
	Rect2(17,586,164,173),
	Rect2(220,567,147,190),
	Rect2(412,557,147,192),
	Rect2(602,545,141,199),
	Rect2(787,540,144,190),
	Rect2(976,529,143,198),
	Rect2(1167,513,141,218),
	Rect2(1357,513,138,221),
	Rect2(17,779,139,220),
	Rect2(208,797,150,208),
	Rect2(403,812,148,199),
	Rect2(596,829,148,182),
	Rect2(787,838,154,173),
	Rect2(977,849,157,162),
	Rect2(1174,826,146,186),
	Rect2(1369,805,137,207),
	Rect2(30,17,147,231),
	Rect2(221,18,159,229),
	Rect2(410,18,172,230),
	Rect2(605,19,173,230),
	Rect2(801,22,170,226),
	Rect2(991,24,171,221),
	Rect2(1184,26,170,222),
	Rect2(1379,26,146,220),
	Rect2(33,282,160,216),
	Rect2(227,282,162,215),
	Rect2(418,280,155,216),
	Rect2(610,278,145,219),
	Rect2(797,277,153,222),
	Rect2(991,276,149,223),
	Rect2(1181,275,153,223),
	Rect2(1373,275,150,224),
	Rect2(31,530,150,228),
	Rect2(214,530,162,228),
	Rect2(394,530,173,227),
	Rect2(582,532,169,226),
	Rect2(773,534,169,225),
	Rect2(965,536,168,220),
	Rect2(1162,535,160,224),
	Rect2(1370,536,144,219),
	Rect2(15,795,160,215),
	Rect2(205,795,161,214),
	Rect2(403,794,154,216),
	Rect2(603,791,147,219),
	Rect2(791,790,152,222),
	Rect2(980,790,155,221),
	Rect2(1172,789,150,223),
	Rect2(1358,787,155,226),
	Rect2(52,33,123,216),
	Rect2(243,32,121,217),
	Rect2(431,32,120,217),
	Rect2(620,31,116,217),
	Rect2(808,16,116,231),
	Rect2(995,11,126,234),
	Rect2(1180,34,124,213),
	Rect2(1363,45,133,203),
	Rect2(47,289,130,215),
	Rect2(239,289,129,215),
	Rect2(429,288,124,215),
	Rect2(617,287,121,216),
	Rect2(805,275,132,227),
	Rect2(993,267,138,235),
	Rect2(1175,292,129,211),
	Rect2(1361,302,131,202),
	Rect2(45,545,135,215),
	Rect2(236,544,133,216),
	Rect2(424,542,130,217),
	Rect2(611,541,124,216),
	Rect2(798,535,127,220),
	Rect2(983,525,130,229),
	Rect2(1177,551,127,208),
	Rect2(1365,557,134,202),
	Rect2(50,801,127,214),
	Rect2(242,801,122,213),
	Rect2(428,800,124,214),
	Rect2(617,797,123,217),
	Rect2(801,779,130,235),
	Rect2(992,776,128,238),
	Rect2(1177,805,128,209),
	Rect2(1359,815,141,200),
	Rect2(34,44,146,202),
	Rect2(231,44,144,201),
	Rect2(423,43,147,202),
	Rect2(610,42,148,201),
	Rect2(805,34,142,199),
	Rect2(997,28,141,196),
	Rect2(1193,6,134,202),
	Rect2(1386,1,122,202),
	Rect2(27,301,151,199),
	Rect2(221,301,144,199),
	Rect2(407,301,149,197),
	Rect2(597,298,150,187),
	Rect2(790,291,150,189),
	Rect2(980,286,148,194),
	Rect2(1175,269,139,196),
	Rect2(1370,256,131,198),
	Rect2(25,565,143,193),
	Rect2(218,562,140,196),
	Rect2(410,559,138,197),
	Rect2(600,555,138,201),
	Rect2(789,548,141,203),
	Rect2(982,543,135,195),
	Rect2(1175,528,128,205),
	Rect2(1368,514,120,211),
	Rect2(25,771,119,212),
	Rect2(214,783,125,203),
	Rect2(404,802,133,198),
	Rect2(595,810,143,191),
	Rect2(785,820,152,188),
	Rect2(973,828,155,181),
	Rect2(1167,835,153,174),
	Rect2(1357,847,164,163),
	Rect2(34,17,150,233),
	Rect2(228,18,148,229),
	Rect2(424,18,146,228),
	Rect2(614,18,151,226),
	Rect2(800,18,159,228),
	Rect2(986,20,162,227),
	Rect2(1167,23,170,226),
	Rect2(1360,27,168,222),
	Rect2(22,277,153,228),
	Rect2(213,279,154,224),
	Rect2(400,279,161,209),
	Rect2(589,279,173,209),
	Rect2(776,278,185,212),
	Rect2(969,280,185,216),
	Rect2(1168,280,169,223),
	Rect2(1349,279,178,224),
	Rect2(13,534,161,223),
	Rect2(210,532,145,224),
	Rect2(399,532,149,223),
	Rect2(588,532,150,220),
	Rect2(774,532,161,219),
	Rect2(974,534,164,220),
	Rect2(1170,535,164,222),
	Rect2(1356,535,175,222),
	Rect2(16,791,161,223),
	Rect2(211,791,155,222),
	Rect2(401,791,165,221),
	Rect2(586,790,167,210),
	Rect2(773,790,178,203),
	Rect2(970,790,164,222),
	Rect2(1161,790,171,225),
	Rect2(1359,790,171,225),
	Rect2(43,17,149,232),
	Rect2(241,18,146,230),
	Rect2(435,20,144,228),
	Rect2(626,21,141,226),
	Rect2(814,20,154,227),
	Rect2(1011,21,149,224),
	Rect2(1200,24,147,204),
	Rect2(1391,27,142,212),
	Rect2(46,279,149,212),
	Rect2(240,278,144,217),
	Rect2(431,279,141,219),
	Rect2(623,279,140,213),
	Rect2(813,279,143,214),
	Rect2(999,279,147,219),
	Rect2(1184,280,151,219),
	Rect2(1360,281,158,218),
	Rect2(26,531,147,227),
	Rect2(216,532,148,226),
	Rect2(405,531,148,221),
	Rect2(592,533,146,216),
	Rect2(782,533,150,216),
	Rect2(976,534,150,220),
	Rect2(1169,535,147,215),
	Rect2(1355,537,152,217),
	Rect2(20,794,138,213),
	Rect2(210,794,140,213),
	Rect2(405,794,140,209),
	Rect2(595,794,139,202),
	Rect2(786,794,151,209),
	Rect2(978,794,156,213),
	Rect2(1167,797,158,212),
	Rect2(1356,799,142,207),
	Rect2(56,8,162,244),Rect2(315,10,182,242),Rect2(570,10,176,242),
	Rect2(835,10,155,242),Rect2(1087,12,154,240),Rect2(1344,8,160,244),
	Rect2(54,264,159,242),Rect2(291,265,178,241),Rect2(552,266,175,240),
	Rect2(822,265,151,241),Rect2(1084,265,149,241),Rect2(1332,264,156,242),
	Rect2(25,521,180,241),Rect2(286,522,173,240),Rect2(555,521,160,241),
	Rect2(819,521,155,240),Rect2(1086,521,148,240),Rect2(1351,517,142,244),
	Rect2(44,776,181,240),Rect2(297,777,173,229),Rect2(557,776,159,234),
	Rect2(814,776,155,238),Rect2(1070,774,147,240),Rect2(1336,773,131,241),
	Rect2(52,12,177,237),Rect2(303,12,185,237),Rect2(558,13,188,237),
	Rect2(804,15,198,235),Rect2(1064,19,185,232),Rect2(1303,22,213,228),
	Rect2(38,267,192,237),Rect2(296,269,191,235),Rect2(547,270,194,234),
	Rect2(797,271,198,233),Rect2(1054,276,189,229),Rect2(1302,275,207,229),
	Rect2(34,524,195,231),Rect2(288,524,203,231),Rect2(533,526,212,229),
	Rect2(785,526,216,229),Rect2(1044,530,211,225),Rect2(1293,529,224,226),
	Rect2(29,778,202,233),Rect2(271,778,213,233),Rect2(528,781,215,230),
	Rect2(781,781,220,230),Rect2(1038,781,211,230),Rect2(1293,781,225,230),
	Rect2(28,26,211,217),Rect2(283,25,212,219),Rect2(538,26,212,219),
	Rect2(791,28,214,220),Rect2(1047,30,209,218),Rect2(1301,30,210,217),
	Rect2(25,285,216,218),Rect2(281,285,213,219),Rect2(536,287,214,216),
	Rect2(787,287,213,216),Rect2(1043,292,206,211),Rect2(1300,293,204,210),
	Rect2(21,539,216,213),Rect2(276,540,218,215),Rect2(534,540,217,215),
	Rect2(787,542,219,213),Rect2(1040,543,217,212),Rect2(1296,543,215,211),
	Rect2(20,799,216,213),Rect2(271,799,219,215),Rect2(526,801,224,213),
	Rect2(783,803,222,212),Rect2(1042,805,220,210),Rect2(1300,804,218,211),
	Rect2(24,24,225,217),Rect2(277,24,229,216),Rect2(532,25,229,215),
	Rect2(787,28,228,213),Rect2(1044,28,224,213),Rect2(1304,29,218,212),
	Rect2(24,284,221,214),Rect2(282,284,215,214),Rect2(539,285,209,214),
	Rect2(797,286,202,213),Rect2(1051,288,202,211),Rect2(1307,290,199,208),
	Rect2(15,538,226,214),Rect2(269,538,232,213),Rect2(523,540,236,212),
	Rect2(775,540,238,212),Rect2(1034,541,234,212),Rect2(1291,542,225,211),
	Rect2(15,797,231,214),Rect2(271,797,225,214),Rect2(527,800,211,210),
	Rect2(786,801,206,210),Rect2(1043,802,204,208),Rect2(1304,802,201,208),
	Rect2(27,23,213,221),Rect2(290,27,216,217),Rect2(541,35,235,209),
	Rect2(796,52,236,194),Rect2(1052,48,215,195),Rect2(1299,41,223,203),
	Rect2(27,280,213,219),Rect2(271,286,220,213),Rect2(516,295,231,205),
	Rect2(768,306,243,195),Rect2(1040,299,221,200),Rect2(1295,295,220,204),
	Rect2(22,531,222,222),Rect2(279,536,228,218),Rect2(530,546,239,209),
	Rect2(787,558,242,197),Rect2(1047,553,223,202),Rect2(1291,540,229,214),
	Rect2(22,789,221,220),Rect2(268,795,230,215),Rect2(515,804,236,206),
	Rect2(765,811,241,200),Rect2(1029,805,227,206),Rect2(1288,795,234,215)]
const VIEWS=[3,3,2,1,0,1,2,3]
var sector=-1
var step=0.
var last=Vector3.ZERO
var cel=-1

func _ready():
	centered=false
	region_enabled=true
	billboard=BaseMaterial3D.BILLBOARD_ENABLED
	alpha_cut=SpriteBase3D.ALPHA_CUT_DISCARD
	alpha_scissor_threshold=.46
	texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	shaded=false

func show_cel(sheet,row,column,mirror):
	# Never reflect lettering. Use the matching left-facing drawings.
	if mirror:
		if sheet==2:
			column=[2,0,1,3][column]
			row=3
		else:
			row=maxi(0,row-1)
			column=[0,0,1,3][column] if sheet==0 else [2,3,1,2][column]
		sheet=3
	cel=sheet*16+row*4+column
	var rect=CELLS[cel]
	texture=SHEETS[sheet]
	region_rect=rect
	preload("res://scripts/cel_isolation.gd").apply(self,cel)
	flip_h=false
	offset=Vector2(-rect.size.x*.5,-2)
	# Keep the player's size stable across sheets with different crops.
	var height=1.94
	if sheet==0 and column==1:height=1.81
	if sheet==2:height=[1.91,2.36,2.44,1.71][column]
	if sheet==3 and row==3:height=[2.36,2.44,1.91,1.71][column]
	if sheet==4:height=[2.07,1.53,1.72,1.76][column]
	pixel_size=height/(rect.size.y-4.)

const HEIGHTS=[1.93,1.8,1.56,1.88,1.93,1.93,1.8,1.56,1.88,1.93,1.9,1.82,1.62,1.86,1.74,1.89,1.74,1.88,1.83,1.96,2.01,2.13,2.34,2.35,1.99,1.92,1.81,1.88,1.82,1.94,2.01,2.19,2.26,2.33,2.37,2.31,2.27,2.05,1.85,1.79,1.8]
func atlas_index(id):
	if id>=641:return 26+int((id-641)/24.)
	if id>=617:return 25
	if id>=593:return 24
	if id>=337:return 16+int((id-337)/32.)
	if id>=313:return 15
	if id>=289:return 14
	if id>=265:return 13
	if id>=241:return 12
	if id>=217:return 11
	if id>=185:return 10
	if id>=169:return 9
	if id>=145:return 8
	if id>=121:return 7
	if id>=105:return 6
	if id>=80:return 5
	return id/16

func pose_frame(id):
	cel=id
	texture=SHEETS[atlas_index(id)]
	var rect=CELLS[id]
	region_rect=rect
	preload("res://scripts/cel_isolation.gd").apply(self,cel)
	offset=Vector2(-rect.size.x*.5,-2)
	if id>=337:
		pixel_size=draw_height(id)/(rect.size.y-4.)
	elif id>=313:
		pixel_size=[1.74,1.8,1.91,2.12,2.24,1.76][(id-313)%6]/(rect.size.y-4.)
	elif id>=289:
		pixel_size=1.87/(rect.size.y-4.)
	elif id>=265:
		pixel_size=(1.76 if id>=277 else 1.85)/(rect.size.y-4.)
	elif id>=217:
		pixel_size=1.78/(rect.size.y-4.)
	elif id>=185:
		pixel_size=1.84/(rect.size.y-4.)
	elif id>=121:
		pixel_size=1.87/(rect.size.y-4.)
	else:pixel_size=HEIGHTS[id-80]/(rect.size.y-4.)

func sequence(ids,phase):
	pose_frame(ids[clampi(int(phase*ids.size()),0,ids.size()-1)])

var last_run_ball=Vector3.ZERO
var running_last=false
var transfer_time=0.
var run_dt=0.
var plant_shift=Vector3.ZERO
var hop=0.
var finish_side=1.
var following_layup=false
var pickup_origin=Vector3.ZERO
var gathering=false
# Rows follow the actual facing of each drawing, in clockwise court order.
const CUT_ROW=[235,259,247,223,217,229,241,253]
var foot_cel=-1
var foot_plant=Vector3.ZERO
var run_time=0.
var exiting_move=false
var prior_move=""
var turn_age=1.
var move_side=1.
var free_dribble=false
var last_visible=Vector3.ZERO
var visible_velocity=Vector3.ZERO

func cut_pose(col):
	pose_frame(CUT_ROW[sector]+col)

func handle_pose(g):
	var u=g.phase
	if g.trick in ["double","stutter"]:u=fposmod(u*2.,1.)
	var rear=sector in [3,4,5]
	if g.trick=="hesitate":
		# Head up, hang, dip past the outside knee, then extend into the drive.
		if rear:
			sequence([222,218,217,217,218,219,220,221,222],u)
		elif sector in [2,6]:
			var side=CUT_ROW[sector]
			var guard=259 if sector==2 else 253
			sequence([guard+1,guard+2,side+2,side+2,guard+2,guard+3,side+3,side+4,guard+4,guard+5],u)
		else:
			var base=CUT_ROW[sector]
			var order=[5,3,1,0,0,1,2,3,4,5] if sector==0 else [0,1,2,2,2,1,3,4,5,0]
			pose_frame(base+order[int(minf(.999,u)*order.size())])
	elif g.trick=="stepback":
		if rear and u>.75:
			sequence([220,219,218,217,218],(u-.75)/.25)
		elif u<.14:cut_pose(1)
		elif u>.88:cut_pose(1 if u>.94 else 3)
		else:sequence([90,91,92,94,93,94,92,94,90],(u-.14)/.74)
		hop=.14*sin(PI*clampf((u-.34)/.32,0.,1.))
	else:
		# Read the incoming hand once. A moving ball crossing the body should not
		# flip the entire drawing back and forth near the middle of the bounce.
		var left=move_side<0.
		if g.trick=="double" and g.phase>=.5:left=not left
		var start=229 if left else 223
		var end=223 if left else 229
		if rear:
			sequence([start,start+1,start+2,start+3,start+4,220,219,218,end,end+1,end+2,end+3,end+4,end+5],u)
		else:
			var source=253 if left else 259
			var dest=259 if left else 253
			if sector in [2,6]:
				var lead=241 if left else 247
				var trail=247 if left else 241
				sequence([source+4,source+3,lead+2,lead+3,lead+4,238,239,trail+4,trail+3,trail+2,235,trail+1,dest+5],u)
			else:
				sequence([source,source+1,source+2,source+3,source+4,237,238,239,240,dest+4,dest+3,dest+2,dest+1,dest+5],u)

var shot_x=0.
var fade=false
var gather_from_run=false
var drawn_yaw=0.
var pivoting=false
var settle=0.

# Keep tracing the same arc when crossing octants or momentarily stopping
# over the braking foot. Gameplay steering has no animation lockout.
func update_turn(yaw,dt,ready_to_cut):
	var gap=angle_difference(drawn_yaw,yaw)
	if not pivoting and ready_to_cut and absf(gap)>.095:
		pivoting=true
		exiting_move=false
		turn_age=0.
		settle=0.
	if not pivoting:
		drawn_yaw=yaw
		return
	drawn_yaw=wrapf(drawn_yaw+clampf(gap,-12.*dt,12.*dt),-PI,PI)
	if absf(gap)<.066:
		settle+=dt
		if settle>.048:
			pivoting=false
			turn_age=minf(turn_age,.14)
	else:settle=0.

func pivot_pose():
	var rear=absf(drawn_yaw)>PI*.5
	var left=drawn_yaw<0.
	var angle=PI-absf(drawn_yaw) if rear else absf(drawn_yaw)
	var col=clampi(roundi(angle*22./PI),0,11)
	if settle>.016:
		var base=(617 if rear else 629)+(6 if left else 0)
		pose_frame(base+roundi(angle*10./PI))
	elif col<4 and turn_age>.025:
		var base=(689 if rear else 701)+(6 if left else 0)
		pose_frame(base+col)
	elif rear:
		# The rear sheet changes facing midway through its second row.
		var arc=[653,654,648,655,649,656,650,657,658,651,652,664] if left else [641,642,643,644,645,646,647,647,621,621,622,622]
		pose_frame(arc[col])
	else:pose_frame((677 if left else 665)+col)

# Pose height includes the raised arm. The underlying torso stays at jersey scale.
func draw_height(id):
	if id>=689:return [1.72,1.67,1.60,1.51,1.56,1.65][(id-689)%6]
	if id>=641:return 1.68-.07*((id-641)%12)/11.
	if id>=617:return [1.86,1.84,1.80,1.77,1.74,1.73][(id-617)%6]
	if id>=605:return [1.78,1.79,1.78,1.79,1.81,1.84][(id-605)%6]
	if id>=593:return [1.84,1.82,1.79,1.76,1.74,1.76][(id-593)%6]
	var col=(id-337)%8
	if id>=529 or id<369:return 1.87
	if id<401:return [1.68,1.69,1.76,1.81,1.88,1.98,2.19,1.97][col]
	if id<417:return [1.69,1.72,1.75,1.8,1.81,1.83,1.88,1.79][col]
	if id<425:return [1.53,1.61,1.72,1.78,1.81,1.84,1.92,1.99][col]
	if id<433:return [1.99,1.88,1.8,1.68,1.55,1.43,1.61,1.78][col]
	if id<465:return 1.84
	if id<497:return [1.86,1.89,1.91,1.94,2.01,2.09,1.93,1.78][col]
	if id<513:return [1.74,1.73,1.72,1.73,1.74,1.75,1.79,1.84][col]
	if id<521:return [1.64,1.7,1.77,1.78,1.81,1.82,1.84,1.92][col]
	return [1.94,1.85,1.77,1.67,1.61,1.51,1.45,1.42][col]

func empty_run(direction,stride):
	var d=posmod(direction,8)
	var start=[361,529,529,561,337,577,545,545][d]
	if d==4 or d==0:
		var old=289 if d==4 else 307
		sequence([start,start+1,old+1,start+2,start+3,old+2,start+4,old+3,start+5,start+6,old+4,start+7,old+5],stride)
		return
	var order=[0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15]
	if d in [3,5]:
		var extra=337 if d==3 else 345
		order=[0,extra-start,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,extra+3-start]
	elif d in [6,7]:
		order=[0,1,2,3,355-start,4,5,6,7,8,9,10,11,12,13,14,15,353-start]
	else:order=[0,1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,296-start,295-start]
	pose_frame(start+order[clampi(int(stride*order.size()),0,order.size()-1)])

func jump_pose(x,lean,u):
	var row=0 if absf(x)<1.65 else (1 if x<0. else 2)
	if lean and row==0:row=3
	var a=369+8*row
	var b=465+8*row
	if u<=1.:
		sequence([a,a+1,a+2,b,a+3,b+1,b+2,a+4,b+3,a+5,b+4,b+5,a+6],u)
	else:sequence([a+6,b+5,b+4,a+7,b+6,b+7],(u-1.)/.3)
	if lean and row!=3:
		rotation.z=signf(x)*-.14*smoothstep(.22,.93,u)*(1.-smoothstep(1.,1.3,u))

func rim_pose(t):
	if t<.52:
		sequence([417,513,418,514,419,515,420,516,421,517,422,518,519,423,520,424],t/.52)
	elif t<.625:pose_frame(424)
	elif t<.86:sequence([425,521,522,426,523,427,524,428,525],(t-.625)/.235)
	else:absorb_landing((t-.86)/.13)

func absorb_landing(u):
	# Feet stay on the floor as the knees load, then open into the ready stance.
	sequence([525,429,526,527,528,430,431,432],u)
	var height=lerpf(1.61,1.43,smoothstep(0.,.48,u))
	height+=.35*smoothstep(.48,1.,u)
	pixel_size=height/(region_rect.size.y-4.)

func scoop_pose(left,plant,rise,euro):
	var a=409 if left else 401
	var b=505 if left else 497
	if plant<1. and not euro:
		# Keep the ball below the shoulder through the last running step.
		sequence([a,b,b+1,b+2],plant)
	elif plant<1.:
		var split=385 if left else 377
		sequence([a,b,b+1,split,split+1,split+2,split+3,split+2,a+1,b+2,a+2,b+3,a+3],plant)
	elif euro:
		sequence([a+3,b+3,a+4,b+4,b+5,a+5,b+6,b+7,a+6],rise)
	else:
		sequence([b+2,a+1,b+3,a+2,b+4,b+5,b+6,b+7],rise)

func layup_descent(left,u):
	var a=409 if left else 401
	var b=505 if left else 497
	sequence([a+6,b+7,b+6,a+7,b+5,b+4,b+3,b+2,b+1,b],u)

func diagonal_drive(direction,u):
	var base=433 if direction==3 else 449
	pose_frame(base+clampi(int(fposmod(u+.5,1.)*16.),0,15))

func sync(g,dt):
	rotation.z=0.
	var p=g.player.position
	run_dt=dt
	var travel=p-last
	plant_shift=Vector3.ZERO
	var delta=Vector2(p.x-last.x,p.z-last.z).length()
	last=p
	if dt==0. or delta>1.:step=0.
	else:step=fposmod(step+delta/2.65,1.)
	var yaw=g.player.rotation.y
	if sector<0 or absf(angle_difference(sector*PI/4.,yaw))>.47:
		sector=posmod(roundi(yaw*4./PI),8)
	var row=VIEWS[sector]
	var mirror=sector in [5,6,7]
	var h=g.ball.position.y-p.y
	var moving=delta>.001 and dt>0.
	if sector==0 or sector==4:mirror=g.hand<0.
	var collecting=g.dunk>=0. or g.state==g.State.GATHER
	if collecting and not gathering:
		gather_from_run=run_time>.045 or prior_move!=""
	if dt<=0. or delta>1. or g.state!=g.State.DRIBBLE or g.dunk>=0.:
		pivoting=false
		drawn_yaw=yaw
		turn_age=1.
		run_time=0.
		prior_move=""
	else:
		turn_age+=dt
		run_time=run_time+dt if moving else 0.
		if prior_move!="" and g.trick=="":
			exiting_move=true
			turn_age=0.
		if g.trick!="" or g.posting:
			pivoting=false
			drawn_yaw=yaw
		else:update_turn(yaw,dt,run_time>.19 and turn_age>.09)
		if g.trick!="" and prior_move!=g.trick:
			move_side=last_visible.x if absf(last_visible.x)>.18 else g.ball.position.x-p.x
		prior_move=g.trick

	var angle=[3,3,1,1,0,2,2,3][sector]
	var t=g.dunk-g.approach_time
	hop=0.
	if collecting and not gathering:
		pickup_origin=leather.position-p
		shot_x=p.x
		fade=g.style.contains("Fade")
		# The two diagonal release banks keep their outside hand. Carry
		# that same wrist through a moving pickup across the center lane.
		if gather_from_run and absf(pickup_origin.x)>.18 and not fade:
			if pickup_origin.x<0.:shot_x=maxf(1.65,shot_x)
			elif shot_x>=1.65:shot_x=-shot_x
	gathering=collecting
	if g.state<=g.State.GATHER:following_layup=g.state==g.State.GATHER and g.finish.kind!=""
	if g.dunk>=0.:
		if t<0.:sequence([369,370,417,513],g.dunk/maxf(.01,g.approach_time))
		else:rim_pose(t)
	elif g.state==g.State.GATHER and g.finish.kind!="":
		var f=g.finish
		finish_side=signf(pickup_origin.x) if gather_from_run and absf(pickup_origin.x)>.18 else f.hand
		var plant=f.clock/f.plant
		var low=599 if finish_side<0. else 593
		var high=low+12
		var euro=f.kind.contains("Euro")
		if gather_from_run and plant<.28:
			sequence([low,low+1,low+2,low+3,low+4],plant/.28)
		elif gather_from_run and plant<1. and not euro:
			var carry=505 if finish_side<0. else 497
			sequence([low+4,carry,carry+1,carry+2,low+3,low+4,low+5],(plant-.28)/.72)
		elif gather_from_run and not euro:
			var lift=505 if finish_side<0. else 497
			sequence([high,high+1,high+2,high+3,high+4,high+5,lift+5,lift+6,lift+7],(f.clock-f.plant)/maxf(.1,g.ideal-f.plant))
		elif gather_from_run and plant<1.:
			var split=385 if finish_side<0. else 377
			sequence([split,split+1,split+2,split+3,high,high+1,high+2,high+3,high+4,high+5],(plant-.28)/.72)
		else:
			scoop_pose(finish_side<0.,plant,(f.clock-f.plant)/maxf(.1,g.ideal-f.plant),euro)
	elif g.launched and following_layup and g.state>=g.State.FLIGHT:
		layup_descent(finish_side<0.,g.age/.37)
	elif g.state==g.State.GATHER:
		var progress=minf(1.,g.charge/maxf(.1,g.ideal))
		if gather_from_run and progress<.21:
			var pickup=599 if pickup_origin.x<0. else 593
			sequence([pickup,pickup+1,pickup+2,pickup+3,pickup+4],progress/.21)
		else:jump_pose(shot_x,fade,progress)
	elif g.launched and p.y>.04:jump_pose(shot_x,fade,1.+minf(.3,g.age*.94))
	elif not following_layup and g.landing_time>.04:jump_pose(shot_x,fade,1.3)
	elif following_layup and g.landing_time>0.:
		absorb_landing(1.-g.landing_time/.23)
	elif g.fake>0.:show_cel(4,angle,[1,2,2,1,0][clampi(int((.24-g.fake)*21.),0,4)],false)
	elif g.trick in ["cross","double","scissor","inout","stepback","hesitate","stutter"]:
		handle_pose(g)
	elif exiting_move and turn_age<.10 and moving and g.state==g.State.DRIBBLE and not g.posting:
		# Carry the receiving wrist through the push-off instead of braking twice.
		var right=last_visible.x>0.
		if sector in [3,4,5]:
			pose_frame((223 if right else 229)+(1 if turn_age<.045 else 5))
		else:
			var row_start=259 if right else 253
			pose_frame(row_start+(5 if turn_age<.05 else 0))
	elif pivoting:
		pivot_pose()
	elif g.landing_time>.09:show_cel(4,angle,3,false)
	elif sector==4 and g.state==g.State.DRIBBLE and not moving and not g.posting:
		var cycle=fposmod(g.bounce/PI+.5,1.)
		if g.hand>0.:sequence([87,86,88,80,84,88,86,87],cycle)
		else:sequence([82,81,83,85,89,83,81,82],cycle)
	elif moving and g.state==g.State.DRIBBLE and not g.posting:
		if sector in [3,5]:
			diagonal_drive(sector,fposmod(g.bounce/PI+.5,1.))
			return
		var first=[145,139,133,127,121,163,157,151][sector]
		var phase=fposmod(g.bounce/PI+.5,2.)
		# Contact, lift and passing stride for each half of a running cycle.
		var beat=int(phase)
		var u=fposmod(phase,1.)
		var passing=169+sector*2+beat
		var push=185+sector*4+beat*2
		var frames=[push+1,first,first+1,first+2,passing,169+sector*2+1-beat,first+5,first+4,first+3,185+sector*4+(1-beat)*2]
		# Hold the planted shoe longer than a passing pose.
		var boundaries=[.125,.21,.29,.37,.5,.63,.71,.79,.875]
		pose_frame(frames[boundaries.bsearch(u)])
		# Cancel root motion during the short contact interval around each floor bounce.
		var signed_phase=u-.06 if u<.56 else u-1.06
		var stride_length=clampf(.75+delta/maxf(.001,dt)*.20,1.,2.25)
		plant_shift=-travel.normalized()*stride_length*signed_phase*(1.-smoothstep(.09,.3,absf(signed_phase)))
	elif moving and g.state>=g.State.FLIGHT:
		empty_run(sector,step)
	elif moving:
		var index=int(step*6.)
		if index==1 or index==4:show_cel(0,row,2 if index==1 else 3,mirror)
		else:show_cel(1,row,[0,0,1,2,2,3][index],mirror)
	else:show_cel(0,row,1 if h<.56 else 0,mirror)

# Palm centres in the original drawings, relative to the planted foot line.
# X is measured from the middle of the cel and Y from its bottom.
const PALMS=[
	Vector2(-111,112),Vector2(-95,57),Vector2(-80,133),Vector2(-82,162),
	Vector2(120,90),Vector2(90,58),Vector2(91,156),Vector2(98,161),
	Vector2(113,97),Vector2(94,61),Vector2(105,156),Vector2(110,171),
	Vector2(119,92),Vector2(102,66),Vector2(102,151),Vector2(106,160),
	Vector2(-99,125),Vector2(-99,94),Vector2(-94,121),Vector2(-97,147),
	Vector2(98,145),Vector2(93,106),Vector2(105,139),Vector2(101,141),
	Vector2(110,108),Vector2(92,120),Vector2(95,128),Vector2(113,126),
	Vector2(108,113),Vector2(96,127),Vector2(99,131),Vector2(111,131),
	Vector2(49,184),Vector2(1,272),Vector2(75,283),Vector2(94,34),
	Vector2(65,145),Vector2(30,256),Vector2(84,267),Vector2(100,34),
	Vector2(66,138),Vector2(32,264),Vector2(74,284),Vector2(91,25),
	Vector2(61,153),Vector2(33,281),Vector2(80,303),Vector2(110,22),
	Vector2(-121,95),Vector2(-85,167),Vector2(-92,169),Vector2(-130,105),
	Vector2(-113,87),Vector2(-87,161),Vector2(-90,168),Vector2(-137,110),
	Vector2(-117,88),Vector2(-86,157),Vector2(-89,172),Vector2(-135,108),
	Vector2(-52,290),Vector2(-93,289),Vector2(-55,166),Vector2(-137,62),
	Vector2(-106,170),Vector2(134,36),Vector2(0,78),Vector2(-135,88),
	Vector2(112,183),Vector2(143,34),Vector2(73,137),Vector2(134,85),
	Vector2(-99,186),Vector2(-153,31),Vector2(-72,139),Vector2(-144,87),
	Vector2(108,192),Vector2(142,38),Vector2(0,94),Vector2(137,75),
	Vector2(-85,118),
	Vector2(87.5,69),
	Vector2(99.5,31),
	Vector2(81.5,88),
	Vector2(-74.5,117),
	Vector2(83,117),
	Vector2(-91,63),
	Vector2(-100,35),
	Vector2(-82,99),
	Vector2(80,119),
	Vector2(-75.5,95),
	Vector2(-90,112),
	Vector2(-88.5,69),
	Vector2(-86,106),
	Vector2(-88.5,85),
	Vector2(-70,119),
	Vector2(-89.5,109),
	Vector2(-65,108),
	Vector2(33,117),
	Vector2(60.5,139),
	Vector2(44.5,196),
	Vector2(63,210),
	Vector2(56,232),
	Vector2(59.5,236),
	Vector2(80,159),
	Vector2(-108.5,136),
	Vector2(-104,123),
	Vector2(-93,123),
	Vector2(-95,122),
	Vector2(96.5,198),
	Vector2(94,239),
	Vector2(86,276),
	Vector2(83,283),
	Vector2(-91.5,282),
	Vector2(-98,288),
	Vector2(-91,276),
	Vector2(-93.5,276),
	Vector2(-99.5,219),
	Vector2(-102.5,174),
	Vector2(-104,125),
	Vector2(-110,109),
	Vector2(67,72),
	Vector2(73.5,88),
	Vector2(69.5,117),
	Vector2(66,67),
	Vector2(70,83),
	Vector2(62.5,136),
	Vector2(79.5,80),
	Vector2(71.5,92),
	Vector2(69.5,136),
	Vector2(64.5,69),
	Vector2(70.5,108),
	Vector2(70.5,142),
	Vector2(77.5,97),
	Vector2(82,99),
	Vector2(80.5,140),
	Vector2(87.5,78),
	Vector2(85,120),
	Vector2(89,153),
	Vector2(76,75),
	Vector2(77.5,90),
	Vector2(77,125),
	Vector2(77.5,62),
	Vector2(78,105),
	Vector2(65.5,129),
	Vector2(-71.5,89),
	Vector2(-63.5,102),
	Vector2(-58.5,143),
	Vector2(-67,67),
	Vector2(-63.5,140),
	Vector2(-60,153),
	Vector2(-79.5,78),
	Vector2(-73.5,98),
	Vector2(-69,134),
	Vector2(-74,78),
	Vector2(-72,126),
	Vector2(-67,154),
	Vector2(-89.5,97),
	Vector2(-77.5,117),
	Vector2(-78.5,149),
	Vector2(-85,95),
	Vector2(-83,123),
	Vector2(-74.5,163),
	Vector2(-82.5,96),
	Vector2(-69.5,121),
	Vector2(-74,161),
	Vector2(-76.5,88),
	Vector2(-79.5,136),
	Vector2(-68,162),
	Vector2(-111,144),
	Vector2(-115,151),
	Vector2(95.5,147),
	Vector2(97,143),
	Vector2(89,174),
	Vector2(82.5,173),
	Vector2(87,180),
	Vector2(86.5,181),
	Vector2(82.5,183),
	Vector2(81,179),
	Vector2(-80,180),
	Vector2(-88.5,172),
	Vector2(-106,171),
	Vector2(-95.5,171),
	Vector2(-94,161),
	Vector2(-94.5,160),
	Vector2(-64.5,77),
	Vector2(-62,73),
	Vector2(-61,71),
	Vector2(-65.5,76),
	Vector2(81,115),
	Vector2(78.5,113),
	Vector2(79,115),
	Vector2(80,112),
	Vector2(76.5,115),
	Vector2(75,122),
	Vector2(79.5,118),
	Vector2(77.5,118),
	Vector2(81,133),
	Vector2(73.5,128),
	Vector2(79,125),
	Vector2(76.5,127),
	Vector2(62,116),
	Vector2(57,123),
	Vector2(59,116),
	Vector2(64,117),
	Vector2(-51,87),
	Vector2(-48.5,93),
	Vector2(-46.5,82),
	Vector2(-53,91),
	Vector2(-61.5,111),
	Vector2(-67.5,119),
	Vector2(-70,114),
	Vector2(-73,125),
	Vector2(-70.5,113),
	Vector2(-70.5,109),
	Vector2(-76.5,120),
	Vector2(-76.5,113),
	Vector2(-82,150),
	Vector2(-89.5,100),
	Vector2(96.5,38),
	Vector2(88,32),
	Vector2(-73.5,98),
	Vector2(97.5,43),
	Vector2(-77,154),
	Vector2(87.5,125),
	Vector2(96,40),
	Vector2(89.5,28),
	Vector2(90,49),
	Vector2(93.5,72),
	Vector2(87,160),
	Vector2(-75.5,125),
	Vector2(-97.5,37),
	Vector2(-84.5,34),
	Vector2(-99,57),
	Vector2(-88,66),
	Vector2(76,120),
	Vector2(86,85),
	Vector2(92.5,42),
	Vector2(83.5,34),
	Vector2(101,53),
	Vector2(92.5,43),
	Vector2(-107.5,131),
	Vector2(-77,136),
	Vector2(-74,132),
	Vector2(-77.5,53),
	Vector2(-81.5,25),
	Vector2(-104.5,94),
	Vector2(101.5,142),
	Vector2(70.5,146),
	Vector2(75,142),
	Vector2(86,49),
	Vector2(86,25),
	Vector2(89.5,100),
	Vector2(-75.5,134),
	Vector2(-65.5,143),
	Vector2(-69.5,135),
	Vector2(-86.5,42),
	Vector2(-75.5,30),
	Vector2(-91.5,87),
	Vector2(80.5,138),
	Vector2(64.5,154),
	Vector2(88.5,142),
	Vector2(89.5,45),
	Vector2(77,23),
	Vector2(94,99),
	Vector2(12.5,53),
	Vector2(83.5,151),
	Vector2(93,167),
	Vector2(101,199),
	Vector2(96.5,179),
	Vector2(90,78),
	Vector2(0,83),
	Vector2(1,130),
	Vector2(1.5,153),
	Vector2(-1.5,110),
	Vector2(-3,101),
	Vector2(-15,62),
	Vector2(-95,99),
	Vector2(-92.5,111),
	Vector2(-86.5,115),
	Vector2(-90.5,116),
	Vector2(-92.5,97),
	Vector2(-92,89),
	Vector2(-96.5,107),
	Vector2(-89.5,117),
	Vector2(-80.5,118),
	Vector2(-87.5,127),
	Vector2(-91.5,114),
	Vector2(-86,104),
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2(0.5,50),
	Vector2(56.5,134),
	Vector2(41,178),
	Vector2(40.5,216),
	Vector2(51,215),
	Vector2(77,59),
	Vector2(3,41),
	Vector2(61,132),
	Vector2(44,188),
	Vector2(68.5,222),
	Vector2(60.5,225),
	Vector2(78,63),
	Vector2(0,42),
	Vector2(-62,133),
	Vector2(-48,188),
	Vector2(-67.5,219),
	Vector2(-57.5,213),
	Vector2(-83,70),
	Vector2(-0.5,44),
	Vector2(49,144),
	Vector2(30,190),
	Vector2(28,214),
	Vector2(54.5,205),
	Vector2(-82.5,67),
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2(51.5,43),
	Vector2(49,68),
	Vector2(42,105),
	Vector2(21,142),
	Vector2(33.5,179),
	Vector2(28,200),
	Vector2(27.5,223),
	Vector2(36,198),
	Vector2(48.5,50),
	Vector2(43,67),
	Vector2(43.5,116),
	Vector2(39.5,152),
	Vector2(27,190),
	Vector2(17.5,208),
	Vector2(34,224),
	Vector2(33,197),
	Vector2(-53,48),
	Vector2(-46,62),
	Vector2(-36.5,109),
	Vector2(-40,146),
	Vector2(-24,185),
	Vector2(-21.5,202),
	Vector2(-36.5,221),
	Vector2(-39.5,190),
	Vector2(51,40),
	Vector2(51,66),
	Vector2(38.5,100),
	Vector2(21.5,137),
	Vector2(14.5,169),
	Vector2(14,193),
	Vector2(26.5,217),
	Vector2(22.5,180),
	Vector2(48.5,66),
	Vector2(50,112),
	Vector2(42.5,125),
	Vector2(47.5,143),
	Vector2(51.5,159),
	Vector2(54,172),
	Vector2(58.5,199),
	Vector2(58,171),
	Vector2(-56.5,65),
	Vector2(-50,108),
	Vector2(-44,128),
	Vector2(-48.5,139),
	Vector2(-50,157),
	Vector2(-54.5,170),
	Vector2(-53.5,188),
	Vector2(-58.5,172),
	Vector2(68,71),
	Vector2(57.5,81),
	Vector2(54.5,96),
	Vector2(48.5,137),
	Vector2(55,161),
	Vector2(50.5,177),
	Vector2(49.5,199),
	Vector2(52,202),
	Vector2(51.5,200),
	Vector2(58,174),
	Vector2(53,142),
	Vector2(55,110),
	Vector2(58,76),
	Vector2(59.5,59),
	Vector2(56,78),
	Vector2(53.5,91),
	Vector2(60.5,113),
	Vector2(63.5,108),
	Vector2(66,109),
	Vector2(63.5,111),
	Vector2(60,97),
	Vector2(58.5,81),
	Vector2(61,77),
	Vector2(56,70),
	Vector2(58,80),
	Vector2(58,95),
	Vector2(53.5,107),
	Vector2(56.5,110),
	Vector2(57.5,116),
	Vector2(58.5,123),
	Vector2(56.5,122),
	Vector2(60,125),
	Vector2(-58,115),
	Vector2(-60,106),
	Vector2(-62.5,101),
	Vector2(-62.5,104),
	Vector2(-62.5,91),
	Vector2(-59,76),
	Vector2(-62,76),
	Vector2(-55,71),
	Vector2(-58,84),
	Vector2(-57.5,93),
	Vector2(-58,101),
	Vector2(-60.5,106),
	Vector2(-59,113),
	Vector2(-60.5,116),
	Vector2(-61,119),
	Vector2(-56.5,122),
	Vector2(39.5,139),
	Vector2(38.5,154),
	Vector2(33,180),
	Vector2(27,184),
	Vector2(39,214),
	Vector2(41,220),
	Vector2(42,192),
	Vector2(41.5,113),
	Vector2(49,143),
	Vector2(43.5,159),
	Vector2(36,180),
	Vector2(40.5,193),
	Vector2(43,213),
	Vector2(43,219),
	Vector2(44.5,194),
	Vector2(48.5,105),
	Vector2(-52.5,144),
	Vector2(-49.5,157),
	Vector2(-35,178),
	Vector2(-36,189),
	Vector2(-42.5,206),
	Vector2(-44,216),
	Vector2(-43.5,187),
	Vector2(-45,94),
	Vector2(43.5,135),
	Vector2(40,156),
	Vector2(36,174),
	Vector2(32.5,190),
	Vector2(32,219),
	Vector2(41,226),
	Vector2(41,182),
	Vector2(32.5,101),
	Vector2(58,81),
	Vector2(55,93),
	Vector2(55.5,125),
	Vector2(56,153),
	Vector2(55,159),
	Vector2(52.5,168),
	Vector2(49,183),
	Vector2(43,186),
	Vector2(-58.5,77),
	Vector2(-57,96),
	Vector2(-57.5,121),
	Vector2(-58,139),
	Vector2(-57,151),
	Vector2(-55,169),
	Vector2(-50.5,178),
	Vector2(-46.5,178),
	Vector2(53.5,70),
	Vector2(52,122),
	Vector2(53,139),
	Vector2(52,155),
	Vector2(54.5,165),
	Vector2(52.5,172),
	Vector2(47,180),
	Vector2(46,193),
	Vector2(39.5,195),
	Vector2(40.5,179),
	Vector2(47.5,173),
	Vector2(52.5,143),
	Vector2(53,122),
	Vector2(61.5,93),
	Vector2(55.5,70),
	Vector2(69,63),
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2(57,137),Vector2(62,125),Vector2(59,82),
	Vector2(54.5,102),Vector2(42,114),Vector2(54,170),
	Vector2(-58.5,138),Vector2(-63,123),Vector2(-60.5,78),
	Vector2(-54.5,101),Vector2(-41.5,113),Vector2(-54,170),
	Vector2(69,161),Vector2(64.5,164),Vector2(61,165),
	Vector2(57.5,168),Vector2(52,175),Vector2(43,181),
	Vector2(-71.5,150),Vector2(-63.5,152),Vector2(-58.5,159),
	Vector2(-51.5,162),Vector2(-45.5,172),Vector2(-37.5,174),
	Vector2(66.5,74),Vector2(65.5,66),Vector2(66,62),
	Vector2(71,59),Vector2(64.5,60),Vector2(79.5,65),
	Vector2(-72,68),Vector2(-70.5,67),Vector2(-70,61),
	Vector2(-70,61),Vector2(-63.5,59),Vector2(-76.5,65),
	Vector2(73.5,80),Vector2(70.5,82),Vector2(77,76),
	Vector2(76,75),Vector2(74.5,73),Vector2(86,74),
	Vector2(-77,77),Vector2(-75.5,79),Vector2(-79.5,75),
	Vector2(-77,75),Vector2(-74.5,73),Vector2(-82.5,74),
	Vector2(82.5,50),Vector2(82,53),Vector2(80,52),
	Vector2(78,52),Vector2(73.5,52),Vector2(76,51),
	Vector2(81,54),Vector2(-82.5,66),Vector2(-78,58),
	Vector2(-74.5,53),Vector2(-70,49),Vector2(-68,51),
	Vector2(-84,51),Vector2(-82,54),Vector2(-79.5,55),
	Vector2(-80.5,53),Vector2(-74.5,51),Vector2(-73.5,51),
	Vector2(-74,55),Vector2(-76.5,57),Vector2(-85,58),
	Vector2(-78,60),Vector2(-84,58),Vector2(-71,57),
	Vector2(82.5,57),Vector2(86.5,55),Vector2(83.5,52),
	Vector2(86,52),Vector2(82,49),Vector2(77,50),
	Vector2(79.5,50),Vector2(74.5,49),Vector2(72.5,47),
	Vector2(70,46),Vector2(71,44),Vector2(67.5,40),
	Vector2(-85,53),Vector2(-86,51),Vector2(-92,51),
	Vector2(-89,50),Vector2(-89,49),Vector2(-82.5,47),
	Vector2(-82.5,56),Vector2(-79.5,55),Vector2(-72.5,53),
	Vector2(-69,51),Vector2(-70,48),Vector2(-64.5,47),
	Vector2(82.5,59),Vector2(83,44),Vector2(90.5,33),
	Vector2(94,21),Vector2(84.5,30),Vector2(89.5,43),
	Vector2(-84.5,60),Vector2(-84,46),Vector2(-87.5,36),
	Vector2(-94.5,24),Vector2(-85.5,35),Vector2(-88,40),
	Vector2(84,71),Vector2(87,57),Vector2(91.5,43),
	Vector2(94,31),Vector2(87.5,41),Vector2(90.5,57),
	Vector2(-84.5,66),Vector2(-89,59),Vector2(-93,47),
	Vector2(-91.5,35),Vector2(-86.5,44),Vector2(-90,57)]
var leather:MeshInstance3D
var release_offset=Vector3.ZERO
var contact=Vector3.ZERO

var was_gather=false
# The free dribble is driven by the live bounce clock and the physical ball.
# A damped hand transfer avoids reversing the ball with the facing sector.
var pocket_v=Vector3.ZERO
func align_ball(g):
	var cam=g.art.camera.global_basis
	var p=g.player.position
	var original=g.ball.position
	if g.state==g.State.DRIBBLE and g.dunk<0. and not g.posting and g.fake<=0. and g.recovery_time<=0. and has_node("InkBones"):
		var offset=original-p
		var dt=clampf(run_dt,0.,.04)
		if g.trick=="":
			offset.y=maxf(.20,original.y)
		offset.z=clampf(offset.z,.31,.72)
		offset.x=clampf(offset.x,-.94,.94)
		if not free_dribble or dt==0.:
			pocket_v=Vector3.ZERO
		else:
			var gain=32. if g.trick!="" else 22.
			var diff=last_visible-offset
			var tangent=pocket_v+gain*diff
			var decay=exp(-gain*dt)
			var next=offset+(diff+tangent*dt)*decay
			pocket_v=(pocket_v-gain*tangent*dt)*decay
			if g.trick=="":next.y=offset.y
			offset=last_visible+(next-last_visible).limit_length(dt*15.)
		var center=p+offset
		center.x=clampf(center.x,-9.39,9.39)
		center.z=clampf(center.z,-5.43,7.89)
		center.y=maxf(.20,center.y)
		last_visible=center-p
		free_dribble=true
		was_gather=false
		release_offset=Vector3.ZERO
		leather.position=center
		leather.basis=cam.scaled(Vector3.ONE*.40)
		leather.material_override.set_shader_parameter("spin",atan2(g.ball.basis.y.z,g.ball.basis.y.y))
		g.shadow.position=Vector3(center.x,.04,center.z)
		return
	var palm=(cam.x*PALMS[cel].x+cam.y*PALMS[cel].y)*pixel_size*scale.x
	var t=g.dunk-g.approach_time
	global_position=p+Vector3.UP*hop+plant_shift
	# Hold a planted whole drawing until the next stride, without delaying controls.
	# Swing frames must continue travelling between drawings. Freezing a
	# passing leg and catching up on each cel change causes a repeated hitch.
	var diagonal_plant=cel>=433 and cel<465 and (cel-433)%16 in [1,12]
	var planted=(cel>=217 and cel<265 and (cel-217)%6 in [2,3]) or diagonal_plant
	if planted and g.state==g.State.DRIBBLE and run_dt>0.:
		if foot_cel!=cel:foot_plant=p
		foot_cel=cel
		global_position=p+(foot_plant-p).limit_length(.13)
	else:foot_cel=-1
	var over_rim=Vector3.ZERO
	if g.dunk>=0. and t>.15 and t<.74:
		# Clear the outside of the hoop first. The wrist travels with the
		# ball until the fingers hook the near lip and the ball rolls inward.
		var lip=g.RIM+Vector3(-.13,0,.35)
		var sweep=smoothstep(.408,.55,t)
		var radius=.685*(1.-sweep)
		var height=.312-19.*pow(minf(0.,t-.466),2.)-.117*smoothstep(.47,.54,t)
		over_rim=g.RIM+Vector3(-.13,0,.35).normalized()*radius+Vector3.UP*height
		var wrist=over_rim-Vector3.UP*.16
		var grip=wrist.lerp(lip,smoothstep(.447,.51,t))
		var hold=smoothstep(.15,.32,t)*(1.-smoothstep(.61,.74,t))
		global_position=p.lerp(grip-palm,hold)
	contact=global_position+palm
	var target=original
	var elapsed=g.dunk if g.dunk>=0. else g.charge
	var pickup=p+pickup_origin
	if cel<337 and gathering and elapsed<.12 and pickup_origin.x*(contact.x-p.x)<-.06:
		# Bring a wrong-side catch through two hands before the final plant.
		if elapsed<.05:pose_frame(98 if pickup_origin.x>0. else 95)
		else:show_cel(4,0,2,false)
		contact=global_position+(cam.x*PALMS[cel].x+cam.y*PALMS[cel].y)*pixel_size*scale.x
	if was_gather and g.state==g.State.FLIGHT:release_offset=leather.position-original
	was_gather=g.state==g.State.GATHER
	if g.dunk>=0.:
		if t<.54:
			var carry=contact+cam.y*.12+cam.z*.12
			target=pickup.lerp(carry,smoothstep(0.,.08,g.dunk)).lerp(over_rim,smoothstep(.32,.37,t))
	elif g.state==g.State.GATHER:
		# Follow the continuous shot pocket, including each side of the Euro.
		target=pickup.lerp(original,smoothstep(.0,.105,g.charge))
		# Keep the held ball on the camera side of the jersey.
		var behind=(target-p).dot(cam.z)
		target+=cam.z*maxf(.16-behind,0.)
	elif g.state==g.State.DRIBBLE:
		var strength=smoothstep(.33,.85,original.y)
		if cel in [82,87]:strength=0.
		if (cel>=121 and cel<217) or (cel>=433 and cel<465):
			strength=smoothstep(.27,.77,original.y)
			if cel>=185 and cel<217:strength=0.
		if cel==64 and g.hand<0.:contact=global_position+(cam.x*104.+cam.y*170.)*pixel_size*scale.x
		if g.trick=="cross":
			strength*=1.-smoothstep(.2,.42,g.phase)*(1.-smoothstep(.58,.80,g.phase))
		if cel in [90,91,92,93,94] and original.x>p.x:
			# The braking stride is asymmetric, especially the trailing wrist.
			var right=[Vector2(75,94),Vector2(82,94),Vector2(99,66),Vector2(89,108),Vector2(91,83)][cel-90]
			contact=global_position+(cam.x*right.x+cam.y*right.y)*pixel_size*scale.x
		# Bounce on the visible side of the planted feet, including on a camera-away drive.
		var bounce=original
		bounce.z=maxf(bounce.z,p.z+.34)
		bounce.x=lerpf(bounce.x,contact.x,.87 if g.trick=="" else .14)
		if (cel>=121 and cel<217) or (cel>=433 and cel<465):
			var lane=1. if sector in [1,2,3,4] else -1.
			bounce.x=p.x+lane*(1.04 if sector in [2,6] else .85)
			bounce.z=p.z+.49
		target=bounce.lerp(contact-cam.y*.145+cam.z*.11,strength)
		if cel>=433 and cel<465 and g.trick=="" and turn_age>=.235:
			# Release from the fingertips, travel freely, then meet the
			# returning hand. Keep depth on the visible side of the shoe.
			var phase=fposmod(g.bounce/PI+.5,1.)
			var flight=minf(phase,1.-phase)
			var finger=contact-cam.y*.145+cam.z*.11
			var arc=1.-pow(1.-minf(1.,flight/.37),2.)
			var floor_point=Vector3(bounce.x,.20,bounce.z)
			target=floor_point.lerp(finger,smoothstep(0.,.34,flight))
			target.y=lerpf(.20,maxf(.20,finger.y),arc)
	elif g.age<.105:
		target+=release_offset*(1.-smoothstep(0.,.105,g.age))
	# Keep a turn from teleporting the dribble between the two silhouettes.
	if ((cel>=121 and cel<217) or (cel>=433 and cel<465)) and running_last and run_dt>0.:
		var gap=target.x-p.x-last_run_ball.x
		if absf(gap)>.65 and transfer_time<=0.:transfer_time=.12
		if transfer_time>0.:
			var u=1.-transfer_time/.12
			var low=Vector3(target.x,.20,p.z+.51)
			target=target.lerp(low,sin(PI*u))
			transfer_time=maxf(0.,transfer_time-run_dt)
		target.x=p.x+move_toward(last_run_ball.x,target.x-p.x,run_dt*14.)
	running_last=((cel>=121 and cel<217) or (cel>=433 and cel<465)) and run_dt>0.
	if not running_last:transfer_time=0.
	last_run_ball=target-p
	# Filter in the moving player's coordinate system. A change of pose can
	# move the annotated wrist a metre without the ball travelling that far.
	var handling=g.state==g.State.DRIBBLE and g.dunk<0. and not g.posting and run_dt>0.
	if handling and free_dribble and ((cel>=121 and cel<217) or (cel>=433 and cel<465)) and g.trick=="" and turn_age>=.235:
		# Interpolate in wrist space across release and catch while preserving floor contact.
		if original.y>.24:
			var rate=clampf(60.*run_dt,0.,2.)
			var goal=target-p
			target=p+last_visible+(goal-last_visible).limit_length(.36*rate)
			if original.y>=.85:
				target=contact+(target-contact).limit_length(.20)
	if handling and free_dribble and (g.trick!="" or pivoting or turn_age<.235):
		var influence=1. if g.trick!="" or pivoting else 1.-smoothstep(.14,.235,turn_age)
		var raw=target
		var goal=target-p
		var error=goal-last_visible
		var rate=clampf(60.*run_dt,0.,2.)
		# Brake into the next wrist target rather than reversing direction
		# instantly at every new drawing. Do not filter the shot release.
		var next=visible_velocity.lerp(error*.42,1.-pow(.50,rate))
		if pivoting:
			# A pivot swaps the wrist target before the ball has changed
			# direction. Keep its incoming speed through the braking step.
			next=visible_velocity.move_toward(next,.085*rate)
		var speed=.225 if g.trick!="" or turn_age<.19 else .21
		var change=next.limit_length(speed)*rate
		if change.dot(error)>error.length_squared():change=error
		target=raw.lerp(p+last_visible+change,influence)
		target=p+last_visible+(target-p-last_visible).limit_length(.30*rate)
		visible_velocity=change/maxf(rate,.001)
	elif handling and free_dribble:
		visible_velocity=((target-p-last_visible)/maxf(.001,run_dt*60.)).limit_length(.22)
	else:visible_velocity=Vector3.ZERO
	free_dribble=handling

	if g.state==g.State.GATHER and g.charge<.12 and run_dt>0.:
		# Preserve the previous pocket during the first steps of the gather.
		target=p+last_visible+(target-p-last_visible).limit_length(16.*run_dt)
	if g.state==g.State.GATHER:release_offset=target-original
	elif g.state==g.State.DRIBBLE:release_offset=Vector3.ZERO
	target.y=maxf(.20,target.y)
	if g.state<=g.State.GATHER and g.dunk<0.:
		target.x=clampf(target.x,-9.39,9.39)
		target.z=clampf(target.z,-5.43,7.89)
	last_visible=target-p
	leather.position=target
	leather.basis=cam.scaled(Vector3.ONE*.40)
	leather.material_override.set_shader_parameter("spin",atan2(g.ball.basis.y.z,g.ball.basis.y.y))
	g.shadow.position=Vector3(target.x,.04,target.z)
