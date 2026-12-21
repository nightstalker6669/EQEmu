return {
    guardian = {
        name = "Guardian of the House",
        zone = 702,
        version = 31,
        template = 921227,
        contact = 702000,
        contact_spawn = 140672,
        group = 920386,
        personal = {920416, 920417, 920418, 920419, 920420},
        shared = {},
        gate = 0,
        guide = {
            npc = 304137140,
            spawn = 304137303
        },
        contact_zone = 702,
        return_point = {90, 314, 62.1951, 0},
        events = {
            {
                id = 304138001,
                name = "Guardian of the House",
                boss = 304138100,
                boss_point = {-91, 326, 62.1951, 0},
                radius = 27,
                phases = {
                    {
                        percent = 70,
                        mode = "relay",
                        seconds = 78,
                        points = {
                            {-91.0, 317.0, 62.1951, 0}
                        },
                        npcs = {304138105},
                        minimum = 3
                    },
                    {
                        percent = 35,
                        mode = "pair",
                        seconds = 78,
                        points = {
                            {-97.0, 332.0, 62.1951, 0},
                            {-85.0, 320.0, 62.5376, 0}
                        },
                        npcs = {304138101, 304138102},
                        window = 20
                    }
                },
                cache = 304138106,
                cache_point = {-83.5, 332.0, 62.1951, 0},
                key_item = 56723,
                key_count = 5
            }
        }
    },
    force = {
        name = "The Force of Eternity",
        zone = 710,
        version = 31,
        template = 921228,
        contact = 710079,
        contact_spawn = 139476,
        group = 920388,
        personal = {920424, 920425, 920428},
        shared = {920426, 920427},
        gate = 0,
        guide = {
            npc = 304138300,
            spawn = 304138420
        },
        contact_zone = 710,
        return_point = {623.0, 1177.0, 136.9533, 0},
        events = {
            {
                id = 304138002,
                name = "The Force of Eternity",
                boss = 304138110,
                boss_point = {-102, 36, -111.7473, 0},
                radius = 27,
                phases = {
                    {
                        percent = 72,
                        mode = "pulse",
                        seconds = 78,
                        points = {
                            {-102, 24, -112.5813, 0},
                            {-90, 36, -110.2667, 0}
                        },
                        npcs = {304138115, 304138114},
                        minimum = 2,
                        window = 13
                    },
                    {
                        percent = 40,
                        mode = "lure",
                        seconds = 78,
                        points = {
                            {-90, 36, -110.2667, 0},
                            {-110, 44, -112.4047, 0}
                        },
                        npcs = {304138114, 304138111},
                        range = 10
                    }
                },
                cache = 304138116,
                cache_point = {-92, 44, -110.2678, 0},
                key_item = 56723,
                key_count = 5
            }
        }
    },
    world = {
        name = "At World's End",
        zone = 709,
        version = 31,
        template = 921229,
        contact = 709089,
        contact_spawn = 137953,
        group = 920387,
        personal = {920421, 920422, 920423},
        shared = {},
        gate = 0,
        guide = {
            npc = 304138301,
            spawn = 304138421
        },
        legacy_hail = true,
        contact_zone = 709,
        return_point = {-6250.0, -581.0, -671.2018, 0},
        events = {
            {
                id = 304138003,
                name = "At World's End",
                boss = 304138120,
                boss_point = {1104, -86, -17.5338, 0},
                radius = 27,
                phases = {
                    {
                        percent = 75,
                        mode = "sequence",
                        seconds = 78,
                        points = {
                            {1092, -86, -19.5532, 0},
                            {1116, -86, -15.5144, 0},
                            {1104, -98, -15.9165, 0}
                        },
                        npcs = {304138123, 304138124, 304138125},
                        order = {1, 3, 2},
                        text = "Read the stations in order: amber, ivory, cobalt."
                    },
                    {
                        percent = 38,
                        mode = "adds",
                        seconds = 78,
                        points = {
                            {1096, -78, -19.8376, 0},
                            {1112, -94, -15.1094, 0}
                        },
                        npcs = {304138121, 304138122}
                    }
                },
                cache = 304138126,
                cache_point = {1114, -78, -16.85, 0},
                key_item = 56723,
                key_count = 5
            }
        }
    },
    cazic = {
        name = "Cazic's Final Stand",
        zone = 711,
        version = 31,
        template = 921230,
        contact = 711072,
        contact_spawn = 140254,
        group = 920389,
        personal = {920429, 920430, 920431},
        shared = {},
        gate = 1,
        guide = {
            npc = 304138302,
            spawn = 304138422
        },
        contact_zone = 711,
        return_point = {-667.0, -286.0, -2.0959, 0},
        events = {
            {
                id = 304138004,
                name = "Cazic's Final Stand",
                boss = 304138130,
                boss_point = {1282, -1139, 0.7495, 0},
                radius = 27,
                phases = {
                    {
                        percent = 75,
                        mode = "hold",
                        seconds = 78,
                        points = {
                            {1270, -1139, -0.0886, 0},
                            {1294, -1139, 2.7136, 0}
                        },
                        npcs = {304138133, 304138134},
                        hold = 4
                    },
                    {
                        percent = 50,
                        mode = "relay",
                        seconds = 78,
                        points = {
                            {1282, -1151, 2.0311, 0}
                        },
                        npcs = {304138135},
                        minimum = 3
                    },
                    {
                        percent = 25,
                        mode = "lure",
                        seconds = 78,
                        points = {
                            {1270, -1139, -0.0886, 0},
                            {1290, -1147, 3.0395, 0}
                        },
                        npcs = {304138133, 304138131},
                        range = 10
                    }
                },
                cache = 304138136,
                cache_point = {1292, -1131, 1.3425, 0},
                key_item = 56725,
                key_count = 6
            }
        }
    },
    awakening = {
        name = "The Awakening",
        zone = 707,
        version = 31,
        template = 921231,
        contact = 707001,
        contact_spawn = 139481,
        group = 0,
        personal = {},
        shared = {},
        gate = 2,
        guide = {
            npc = 304138303,
            spawn = 304138423
        },
        contact_zone = 707,
        return_point = {-53.0, -154.0, -38.6864, 0},
        events = {
            {
                id = 304138005,
                name = "The Awakening",
                boss = 304138140,
                boss_point = {-30, -219, -39.4578, 0},
                radius = 27,
                phases = {
                    {
                        percent = 72,
                        mode = "sequence",
                        seconds = 78,
                        points = {
                            {-42, -219, -38.9344, 0},
                            {-18, -219, -38.7227, 0},
                            {-30, -231, -39.4578, 0}
                        },
                        npcs = {304138143, 304138144, 304138145},
                        order = {1, 3, 2},
                        text = "Read the stations in order: amber, ivory, cobalt."
                    },
                    {
                        percent = 36,
                        mode = "balance",
                        seconds = 78,
                        points = {
                            {-38, -211, -39.1795, 0},
                            {-22, -227, -38.9677, 0}
                        },
                        npcs = {304138141, 304138142}
                    }
                },
                cache = 304138146,
                cache_point = {-20, -211, -38.8452, 0},
                key_item = 56725,
                key_count = 7
            }
        }
    },
    sanctum = {
        name = "Sanctum Somnium",
        zone = 708,
        version = 31,
        template = 921232,
        contact = 708026,
        contact_spawn = 139852,
        group = 0,
        personal = {},
        shared = {},
        gate = 3,
        guide = {
            npc = 304138304,
            spawn = 304138424
        },
        contact_zone = 708,
        return_point = {-8.0, -158.0, -3.7923, 0},
        events = {
            {
                id = 304138006,
                name = "Taking the Tower",
                boss = 304138150,
                boss_point = {-2, 151, -3.7922, 0},
                radius = 27,
                phases = {
                    {
                        percent = 75,
                        mode = "adds",
                        seconds = 78,
                        points = {
                            {-10, 159, -3.7924, 0},
                            {6, 143, -3.7921, 0}
                        },
                        npcs = {304138151, 304138152}
                    },
                    {
                        percent = 38,
                        mode = "relay",
                        seconds = 78,
                        points = {
                            {-2, 139, -3.792, 0}
                        },
                        npcs = {304138155},
                        minimum = 3
                    }
                }
            },
            {
                id = 304138007,
                name = "The Essence of Dreams",
                boss = 304138160,
                boss_point = {10, 147, -3.7922, 0},
                radius = 27,
                phases = {
                    {
                        percent = 72,
                        mode = "lure",
                        seconds = 78,
                        points = {
                            {22, 147, -3.7922, 0},
                            {2, 155, -3.7923, 0}
                        },
                        npcs = {304138164, 304138161},
                        range = 10
                    },
                    {
                        percent = 36,
                        mode = "sequence",
                        seconds = 78,
                        points = {
                            {-2, 147, -3.7922, 0},
                            {22, 147, -3.7922, 0},
                            {10, 135, -3.792, 0}
                        },
                        npcs = {304138163, 304138164, 304138165},
                        order = {1, 3, 2},
                        text = "Read the stations in order: amber, ivory, cobalt."
                    }
                }
            },
            {
                id = 304138008,
                name = "Under the Sea",
                boss = 304138170,
                boss_point = {-2, 151, -3.7922, 0},
                radius = 27,
                phases = {
                    {
                        percent = 75,
                        mode = "pulse",
                        seconds = 78,
                        points = {
                            {-2, 163, -2.9657, 0},
                            {-2, 139, -3.792, 0}
                        },
                        npcs = {304138175, 304138174},
                        minimum = 2,
                        window = 13
                    },
                    {
                        percent = 38,
                        mode = "hold",
                        seconds = 78,
                        points = {
                            {10, 151, -3.7922, 0},
                            {-2, 139, -3.792, 0}
                        },
                        npcs = {304138173, 304138174},
                        hold = 4
                    }
                }
            },
            {
                id = 304138009,
                name = "Islands of Sand",
                boss = 304138180,
                boss_point = {10, 147, -3.7922, 0},
                radius = 27,
                phases = {
                    {
                        percent = 72,
                        mode = "pair",
                        seconds = 78,
                        points = {
                            {2, 155, -3.7923, 0},
                            {18, 139, -3.7921, 0}
                        },
                        npcs = {304138181, 304138182},
                        window = 20
                    },
                    {
                        percent = 36,
                        mode = "sequence",
                        seconds = 78,
                        points = {
                            {22, 147, -3.7922, 0},
                            {10, 135, -3.792, 0},
                            {10, 159, -3.7924, 0}
                        },
                        npcs = {304138183, 304138184, 304138185},
                        order = {1, 3, 2},
                        text = "Read the stations in order: amber, ivory, cobalt."
                    }
                }
            },
            {
                id = 304138010,
                name = "Elements of a Dream",
                boss = 304138190,
                boss_point = {-2, 151, -3.7922, 0},
                radius = 27,
                phases = {
                    {
                        percent = 75,
                        mode = "balance",
                        seconds = 78,
                        points = {
                            {-10, 159, -3.7924, 0},
                            {6, 143, -3.7921, 0}
                        },
                        npcs = {304138191, 304138192}
                    },
                    {
                        percent = 38,
                        mode = "hold",
                        seconds = 78,
                        points = {
                            {-2, 139, -3.792, 0},
                            {-2, 163, -2.9657, 0}
                        },
                        npcs = {304138193, 304138194},
                        hold = 4
                    }
                }
            },
            {
                id = 304138011,
                name = "The Cages of Testing",
                boss = 304138200,
                boss_point = {10, 147, -3.7922, 0},
                radius = 27,
                phases = {
                    {
                        percent = 75,
                        mode = "relay",
                        seconds = 78,
                        points = {
                            {-2, 147, -3.7922, 0}
                        },
                        npcs = {304138205},
                        minimum = 3
                    },
                    {
                        percent = 38,
                        mode = "lure",
                        seconds = 78,
                        points = {
                            {10, 135, -3.792, 0},
                            {2, 155, -3.7923, 0}
                        },
                        npcs = {304138203, 304138201},
                        range = 10
                    }
                }
            },
            {
                id = 304138012,
                name = "Morell Ascendant",
                boss = 304138210,
                boss_point = {-2, 151, -3.7922, 0},
                radius = 27,
                phases = {
                    {
                        percent = 75,
                        mode = "sequence",
                        seconds = 78,
                        points = {
                            {-2, 163, -2.9657, 0},
                            {-14, 151, -3.7922, 0},
                            {10, 151, -3.7922, 0}
                        },
                        npcs = {304138213, 304138214, 304138215},
                        order = {2, 1, 3},
                        text = "Read the stations in order: cobalt, amber, ivory."
                    },
                    {
                        percent = 50,
                        mode = "pulse",
                        seconds = 78,
                        points = {
                            {10, 151, -3.7922, 0},
                            {-14, 151, -3.7922, 0}
                        },
                        npcs = {304138215, 304138214},
                        minimum = 2,
                        window = 13
                    },
                    {
                        percent = 25,
                        mode = "pair",
                        seconds = 78,
                        points = {
                            {-10, 159, -3.7924, 0},
                            {6, 143, -3.7921, 0}
                        },
                        npcs = {304138211, 304138212},
                        window = 20
                    }
                }
            }
        }
    }
}
