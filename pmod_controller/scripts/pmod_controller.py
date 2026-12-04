import serial


fpga = serial.Serial("COM12", baudrate=115200, timeout=1)


while True:
    x = input()
    try:
        value = int(x)
        if 0 <= value <= 255:
            fpga.write(bytes([value]))

            response = fpga.read()
            reg = int.from_bytes(response, byteorder='little')
            print(f"Текущее значение регистра ПЛИС: {reg}(0x{reg:02X})")

            if reg != value:
                raise ValueError("Значение регистра ПЛИС не соответствует заданному")
            
        else:
            print("Введите число от 0 до 255")
    except Exception as e:
        print(e)