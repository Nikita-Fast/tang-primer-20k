import serial


fpga = serial.Serial("COM12", baudrate=115200, timeout=1)


while True:
    x = input()
    try:
        value = int(x)
        if 0 <= value <= 255:
            fpga.write(bytes([value]))
        else:
            print("Введите число от 0 до 255")
    except Exception as e:
        print(e)