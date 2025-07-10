from visa import VisaDeviceException, VisaPlug
import pyvisa
import socket
import json
import time
global visa_device_dict
visa_device_dict = {}


def handle_client():
    server = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
    server.bind(("127.0.0.1", 2077))
    server.listen(1)  
    print("等待Lua连接...")
    client, addr = server.accept()
    print(f"已连接: {addr}")
    
    try:
        # 保持连接的核心循环
        while True:
            # 接收请求
            request = client.recv(1024).decode('utf-8')
            if not request: 
                print("客户端断开连接")
                break
                
            print("收到请求:", request)
            
            # 处理请求逻辑
            if "get_visa_device" in request:
                obj = {"data": "device list", "device_list": get_visa_device()}
                response = json.dumps(obj) + "\n"
                client.send(response.encode())
                
            elif "new_visa_device" in request:
                parts = request.split(";")
                if len(parts) < 2:
                    response = json.dumps({"error": "unreconigzed format"}) + "\n"
                    client.send(response.encode())
                    continue
                    
                device_name = parts[0]
                visa_resource_name = parts[1]
                
                # 创建新设备
                visaDevice = VisaPlug(
                    visa_resource_name=visa_resource_name,
                    resource_manager='C:/Windows/System32/visa32.dll',
                    timeout=5
                )
                visa_device_dict[device_name] = visaDevice
                # visa_device_dict[device_name].open()
                response = json.dumps({"data": f"have create {device_name}"}) + "\n"
                client.send(response.encode())
                
            elif "connect_visa_device" in request:
                device_name = request.split(";")[0]
                if device_name not in visa_device_dict:
                    response = json.dumps({"error": f"device {device_name} nofound"}) + "\n"
                    client.send(response.encode())
                    continue
                device = visa_device_dict[device_name]
                # print(device,type(device))
                device.open()
                # print(f"@@@@@@@@@@@@@@@@2")
                # connected = device.connected()
                # print(connected)
                status = "connect successful"
                response = json.dumps({"data": status}) + "\n"
                client.send(response.encode())
                
            elif "disconnect_visa_device" in request:
                device_name = request.split(";")[0]
                if device_name not in visa_device_dict:
                    response = json.dumps({"error": f"device {device_name} nofound"}) + "\n"
                    client.send(response.encode())
                    continue
                    
                visa_device_dict[device_name].close()
                status = "disconnect success"
                response = json.dumps({"data": status}) + "\n"
                client.send(response.encode())

            elif "send_only" in request:
                parts = request.split(";")
                if len(parts) < 2:
                    response = json.dumps({"error": "unreconigzed format"}) + "\n"
                    client.send(response.encode())
                    continue
                    
                device_name = parts[0]
                cmd = parts[1]
                
                if device_name not in visa_device_dict:
                    response = json.dumps({"error": f"device {device_name} no available"}) + "\n"
                    client.send(response.encode())
                    continue

                ret = visa_device_dict[device_name].write(cmd)
                obj = {"data": f"success send {device_name} {cmd}"}
                response = json.dumps(obj) + "\n"
                client.send(response.encode())

            elif "send_receive" in request:
                parts = request.split(";")
                if len(parts) < 2:
                    response = json.dumps({"error": "unreconigzed format"}) + "\n"
                    client.send(response.encode())
                    continue
                    
                device_name = parts[0]
                cmd = parts[1]
                
                if device_name not in visa_device_dict:
                    response = json.dumps({"error": f"device {device_name} no available"}) + "\n"
                    client.send(response.encode())
                    continue

                ret = visa_device_dict[device_name].query(cmd)
                obj = {"data": f"receieve {device_name} response", "device_reply": ret}
                response = json.dumps(obj) + "\n"
                client.send(response.encode())
                
            else:
                response = json.dumps({"error": "UNKONW CMD"}) + "\n"
                client.send(response.encode())
                
    except (ConnectionResetError, BrokenPipeError) as e:
        print(f"连接错误: {e}")
    except Exception as e:
        print(f"处理错误: {e}")
    finally:
        client.close()
        print("连接已关闭")
        
        # 清理所有设备连接
        for name, device in visa_device_dict.items():
            try:
                # if device.connected():
                device.close()
                print(f"已关闭设备: {name}")
            except Exception as e:
                print(f"关闭设备 {name} 时出错: {e}")



# smu = VisaPlug(visa_resource_name="GPIB0::22::INSTR",resource_manager= 'C:/Windows/System32/visa32.dll',timeout=5)
# smu.open()
# print(smu.query('MEAS:VOLT?'))
# smu.close()


# smu = VisaPlug(visa_resource_name="ASRL7::INSTR",resource_manager= '@py',timeout=5)
# smu.open()
# print(smu.query('VSET1?'))
# print(smu.query('ISET1?'))
# smu.close()

# USB0::0x0957::0xCD18::MY51142146::0::INSTR
# scan = ScanDevice()
# scan.open()
# scan.get_sn_pn_from_scan_device()
# scan.close()

def get_visa_device():
    rm = pyvisa.ResourceManager('C:/Windows/System32/visa32.dll')
    rm_address = rm.list_resources()
    print(rm_address, type(rm_address))
    return rm_address


if __name__ == "__main__":
    handle_client()
    # get_visa_device()
    # visa_device_dict  = {}
    # smu = VisaPlug(visa_resource_name="USB0::0x0957::0xCD18::MY51142146::0::INSTR",resource_manager= 'C:/Windows/System32/visa32.dll',timeout=5)
    # visa_device_dict["smu"] = smu
    # visa_device_dict["smu"].open()
    # print(visa_device_dict["smu"].query('*IDN?'))
    # visa_device_dict["smu"].close()