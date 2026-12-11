"""Independent screen-coordinate reference for A1 Alien Patrol (6-bit RGB)."""
ALIENS = [
    ["00011000", "00111100", "01111110", "11011011", "11111111", "00100100", "01011010", "10000001"],
    ["01000010", "00100100", "01111110", "10111101", "11111111", "01100110", "01011010", "00100100"],
    ["00111100", "01111110", "11100111", "10111101", "11111111", "01011010", "10000001", "01000010"],
]
FEET = [("00100100", "01000010"), ("10000001", "01000010"), ("01000010", "00100100")]
SHIP = ["00011000", "00011000", "00111100", "00111100", "01111110", "11111111", "11111111", "11011011"]
LOGO = [["00111000", "01101100", "11000110", "11000110", "11111110", "11000110", "11000110", "11000110"],
        ["00011000", "00111000", "00011000", "00011000", "00011000", "00011000", "00011000", "01111110"]]
BURSTS = [["10000001", "01000010", "00100100", "00011000", "00011000", "00100100", "01000010", "10000001"],
          ["00011000", "01000010", "10100101", "00000000", "00000000", "10100101", "01000010", "00011000"]]


def column(shot_number):
    return (1, 2, 3, 4, 4, 3, 2, 1)[shot_number % 8]


def pixel(x, y, frame, active=True):
    if not active or not (0 <= x < 640 and 0 <= y < 480):
        return 0
    frame %= 512
    march = frame // 4
    origin_x = 64 + (march if march < 64 else 127-march)
    origin_y = 56 + (frame // 128)*8
    shot = frame % 64
    target = column(frame // 64)
    target_x = origin_x + target*64 + 16
    next_target = column(frame//64+1)
    ship_x = target_x
    if shot >= 48:
        ship_x += (1 if next_target > target else -1 if next_target < target else 0) * (shot-48)*4
    if 32 <= x < 64 and 24 <= y < 40:
        if LOGO[(x-32)//16][(y-24)//2][((x-32)%16)//2] == '1':
            return 63
    fx, fy = x-origin_x, y-origin_y
    if 0 <= fx < 448 and 0 <= fy < 192 and fx % 64 < 32 and fy % 64 < 32:
        col, row = fx//64, fy//64
        px, py = (fx % 64)//4, (fy % 64)//4
        hit = row == 2 and col == target
        if hit and 29 <= shot < 45 and BURSTS[(frame//2)%2][py][px] == '1':
            return 52 if (frame//2)%2 else 60
        sprite_line = FEET[row][py-6] if (frame//16)%2 and py >= 6 else ALIENS[row][py]
        if not (hit and shot >= 29) and sprite_line[px] == '1':
            return (55, 15, 28)[row]
    sx, sy = x-(ship_x-16), y-(origin_y+320)
    if 0 <= sx < 32 and 0 <= sy < 32 and SHIP[sy//4][sx//4] == '1':
        return 63 if 12 <= sx < 20 and 8 <= sy < 20 else 15
    laser_y = origin_y+312-shot*6
    if shot < 29 and target_x-1 <= x <= target_x+1 and laser_y <= y < laser_y+10:
        return 63
    if ship_x-4 <= x < ship_x+4 and 32 <= sy < (40 if (frame//2)%2 else 36):
        return 52
    if y == 450 and 48 <= x < 592:
        return 9
    star_y = (y+frame//4) % 512
    cx, cy = (x % 512)//16, star_y//16
    hash_value = (cx ^ (cy*2) ^ (cx*8) ^ (cy//2)) % 32
    if hash_value % 8 == 3 and x % 16 == hash_value//4 and star_y % 16 == (hash_value ^ cx) % 16:
        return 21 if ((hash_value//16) ^ ((frame//32)%2)) else 1
    return 0
