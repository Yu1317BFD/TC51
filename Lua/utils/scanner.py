import tkinter as tk
from tkinter import simpledialog
import threading
import time
import sys


def get_scanned_code(timeout=None):
    """弹窗获取扫码内容，支持超时设置

    Args:
        timeout (int): 超时时间（秒），默认为 None 表示无超时

    Returns:
        str: 扫码内容（输入后按回车），超时返回 None
    """
    # 创建隐藏的主窗口
    root = tk.Tk()
    root.withdraw()  # 隐藏主窗口
    root.title("扫码输入窗口")

    # 用于存储结果的字典
    result = {"value": None, "closed": False}

    # 创建对话框窗口
    dialog = tk.Toplevel(root)
    dialog.title("请扫码")
    dialog.geometry("400x150+500+300")  # 宽400x高150, 位置(500,300)
    dialog.attributes("-topmost", True)  # 置顶窗口

    # 添加提示标签
    label = tk.Label(dialog, text="请扫描二维码：", font=("Arial", 16))
    label.pack(pady=15)

    # 添加输入框
    entry_var = tk.StringVar()
    entry = tk.Entry(dialog, textvariable=entry_var, font=("Arial", 14), width=30)
    entry.pack(pady=10)
    entry.focus_set()  # 设置焦点到输入框

    # 添加超时提示标签（初始隐藏）
    timeout_label = tk.Label(dialog, text="", fg="red", font=("Arial", 10))

    def submit():
        """提交结果并关闭窗口"""
        result["value"] = entry_var.get()
        dialog.destroy()
        root.destroy()
        result["closed"] = True

    # 绑定回车事件（扫码枪通常会发送回车）
    entry.bind("<Return>", lambda event: submit())

    # 添加提交按钮
    btn = tk.Button(dialog, text="确定", command=submit, font=("Arial", 12), width=10)
    btn.pack(pady=5)
    
    # 记录开始时间
    start_time = time.time()

    # 超时处理函数
    def check_timeout():
        nonlocal start_time
        if result["closed"]:
            return

        current_time = time.time()
        elapsed = current_time - start_time
        remaining = timeout - elapsed

        if remaining <= 0:
            # 超时处理：检查输入框内容
            content = entry_var.get().strip()
            if content:
                # 如果输入框有内容，视为有效输入
                result["value"] = content
            # 设置超时标签
            timeout_label.config(text="扫码超时，窗口即将关闭！")
            timeout_label.pack(pady=5)
            dialog.update()
            time.sleep(1)  # 显示1秒
            dialog.destroy()
            root.destroy()
            return

        # 更新显示
        if remaining <= 5:  # 最后5秒显示倒计时
            if not timeout_label.winfo_viewable():
                timeout_label.pack(pady=5)
            timeout_label.config(text=f"剩余时间: {remaining:.1f}秒")

        # 继续检查
        dialog.after(100, check_timeout)

    if timeout is not None and timeout > 0:
        # 启动检查
        dialog.after(100, check_timeout)

    # 窗口关闭时的处理
    def on_closing():
        """窗口关闭时的回调"""
        result["closed"] = True
        root.destroy()

    dialog.protocol("WM_DELETE_WINDOW", on_closing)

    # 启动主循环
    root.mainloop()

    return result["value"]


# if __name__ == "__main__":
#     # 示例用法：5秒超时
#     print("测试5秒超时...")
#     scanned = get_scanned_code(timeout=10)
#     if scanned:
#         print(f"扫描成功: {scanned}")
#     else:
#         print("扫描超时或取消")

    # # 示例用法：无超时
    # print("\n测试无超时...")
    # scanned = get_scanned_code()
    # if scanned:
    #     print(f"扫描成功: {scanned}")
    # else:
    #     print("扫描取消")

if __name__ == "__main__":
    timeout_ms = None
    if len(sys.argv) > 1:
        try:
            timeout_ms = int(sys.argv[1])  # 毫秒
        except ValueError:
            timeout_ms = None
    
    # 将毫秒转换为秒（小数秒）
    timeout_seconds = timeout_ms / 1000.0 if timeout_ms is not None else None
    
    scanned = get_scanned_code(timeout_seconds)
    if scanned is not None:
        print(scanned)
    else:
        print("")
