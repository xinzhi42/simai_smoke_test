from dataclasses import dataclass, asdict, field
from typing import Dict, Any
import os


@dataclass
class SimAIConfig:
    # 基础功能开关
    ENABLE_QCN: int = 1
    USE_DYNAMIC_PFC_THRESHOLD: int = 1

    # 数据包参数
    PACKET_PAYLOAD_SIZE: int = 1000

    # 输出路径基目录
    base_output: str = ""

    # 文件路径（会根据 tag 自动生成）
    FLOW_FILE: str = ""
    TRACE_FILE: str = ""
    TRACE_OUTPUT_FILE: str = ""
    FCT_OUTPUT_FILE: str = ""
    PFC_OUTPUT_FILE: str = ""
    QLEN_MON_FILE: str = ""
    BW_MON_FILE: str = ""
    RATE_MON_FILE: str = ""
    CNP_MON_FILE: str = ""
    SWITCH_FORWARD_OUTPUT_FILE: str = ""
    SEND_OUTPUT_FILE: str = ""
    OOO_BUFFER_OUTPUT_FILE: str = ""
    APS_SELECTED_OUTPUT_FILE: str = ""

    # 监控参数 Interval 设为 0 表示关闭
    MON_START: int = 0
    MON_END: int = 30000
    QP_MON_INTERVAL: int = 1000 # us
    
    QLEN_MON_INTERVAL: int = 10000 # us
    BW_MON_INTERVAL: int = 10000 # us
    SWITCH_OUTPORT_MON_INTERVAL: int = 1 # 0: turn-off, other on
    APS_SELECTED_MON_INTERVAL: int = 10000 # ns

    # 模拟器参数
    SIMULATOR_STOP_TIME: float = 40000000000000.00

    # 负载均衡
    MIX_LB_RATIO: float = 0 # ECMP APS run in a mix
    LB_MODE: int = 1
    HASH_TYPE: int = 0
    MAX_OOO_SIZE: int = 64
    APS_INDICATOR_MASK: int = 7
    APS_UPDATE_FREQUENCY: int = 1
    LETFLOW_TIMEOUT: int = 500
    LETFLOW_AGING_TIME: int = 2

    # 拥塞控制
    CC_MODE: int = 1
    ALPHA_RESUME_INTERVAL: int = 1
    RATE_DECREASE_INTERVAL: int = 4
    CLAMP_TARGET_RATE: int = 0
    RP_TIMER: int = 900
    EWMA_GAIN: float = 0.00390625
    FAST_RECOVERY_TIMES: int = 1
    RATE_AI: str = "50Mb/s"
    RATE_HAI: str = "100Mb/s"
    MIN_RATE: str = "100Mb/s"
    DCTCP_RATE_AI: str = "1000Mb/s"

    # 链路层
    ERROR_RATE_PER_LINK: float = 0.0
    L2_CHUNK_SIZE: int = 4000
    L2_ACK_INTERVAL: int = 1
    L2_BACK_TO_ZERO: int = 0

    # 窗口控制
    HAS_WIN: int = 1
    GLOBAL_T: int = 0
    VAR_WIN: int = 1
    FAST_REACT: int = 1
    U_TARGET: float = 0.95
    MI_THRESH: int = 0
    INT_MULTI: int = 1
    MULTI_RATE: int = 0
    SAMPLE_FEEDBACK: int = 0
    PINT_LOG_BASE: float = 1.05
    PINT_PROB: float = 1.0

    # 限速
    RATE_BOUND: int = 1

    # ACK 优先级
    ACK_HIGH_PRIO: int = 0

    # 链路控制
    LINK_DOWN: str = "0 0 0"

    # trace 控制
    ENABLE_TRACE: int = 1

    # 映射参数
    KMAX_MAP: str = "6 25000000000 400 50000000000 800 100000000000 1600 200000000000 1200 400000000000 3200 1600000000000 2400"
    KMIN_MAP: str = "6 25000000000 100 50000000000 200 100000000000 400 200000000000 300 400000000000 800 1600000000000 600"
    PMAX_MAP: str = "6 25000000000 0.2 50000000000 0.2 100000000000 0.2 200000000000 0.8 400000000000 0.2 1600000000000 0.2"

    # 缓冲区
    BUFFER_SIZE: int = 32

    def apply_tag(self, tag: str, base_output: str):
        """根据 tag 更新所有输出文件路径"""
        self.base_output = base_output
        outdir = os.path.join(self.base_output, tag)
        os.makedirs(outdir, exist_ok=True)
        self.FLOW_FILE = f"{outdir}/flow1.txt"
        self.TRACE_FILE = f"{outdir}/trace1.txt"
        self.TRACE_OUTPUT_FILE = f"{outdir}/mix.tr"
        self.FCT_OUTPUT_FILE = f"{outdir}/fct.txt"
        self.PFC_OUTPUT_FILE = f"{outdir}/pfc.txt"
        self.QLEN_MON_FILE = f"{outdir}/qlen.txt"
        self.BW_MON_FILE = f"{outdir}/bw.txt"
        self.RATE_MON_FILE = f"{outdir}/rate.txt"
        self.CNP_MON_FILE = f"{outdir}/cnp.txt"
        self.SWITCH_FORWARD_OUTPUT_FILE = f"{outdir}/switch_forward.txt"
        self.SEND_OUTPUT_FILE = f"{outdir}/send.txt"
        self.OOO_BUFFER_OUTPUT_FILE = f"{outdir}/ooo_buffer.txt"
        self.APS_SELECTED_OUTPUT_FILE = f"{outdir}/aps_selected.txt"

    def to_dict(self) -> Dict[str, Any]:
        """转换为字典，保持 key 顺序"""
        return asdict(self)

    def save(self, filename: str = "simai_config.cfg"):
        """保存为配置文件"""
        with open(filename, "w") as f:
            for k, v in self.to_dict().items():
                if k == "base_output":  # 不写入配置文件
                    continue
                f.write(f"{k} {v}\n")
        print(f"配置文件已保存到 {filename}")


if __name__ == "__main__":
    
    import argparse

    parser = argparse.ArgumentParser()
    parser.add_argument("--tag", type=str, default="default", help="输出路径下的 tag 子目录")
    parser.add_argument("--base_dir", type=str, default="default", help="output base 输出路径")
    parser.add_argument("--config", type=str, default="default", help="config 输出路径")

    parser.add_argument("--PACKET_PAYLOAD_SIZE", type=int, help="包负载大小")
    parser.add_argument("--BUFFER_SIZE", type=int, help="交换机缓冲大小")
    parser.add_argument("--LB_MODE", type=int, help="负载均衡算法,0:ECMP, 1:APS (基于INT的动态包喷洒), 2:RPS (随机包喷洒), 3:FlowBender, 4:LetFlow")
    parser.add_argument("--MIX_LB_RATIO", type=float, help="混合负载均衡比例,0: 禁用混合,其他比例(0.0~1.0) 表示 ECMP、APS 混合运行中 ECMP 的占比")
    parser.add_argument("--HASH_TYPE", type=int, help="哈希函数,0:MurmurHash3 (ECMP默认哈希算法), 1:CRC32, 2:Jenkins, 3:SymHash")
    parser.add_argument("--APS_INDICATOR_MASK ", type=int, help="APS参数:路径评估指标掩码,001:ecn, 010:队列深度, 100:链路利用率, 111: all,请输入十进制数")
    parser.add_argument("--APS_UPDATE_FREQUENCY ", type=int, help="APS参数:路径信息更新频率")
    parser.add_argument("--LETFLOW_TIMEOUT ", type=int, help="LetFlow参数:表项超时周期(us)")
    parser.add_argument("--LETFLOW_AGING_TIME ", type=int, help="LetFlow参数:表项过期时长(ms)")
    parser.add_argument("--MAX_OOO_SIZE", type=int, help="乱序容忍窗口大小,端侧最大可接收乱序包数量，0 时自配置为 Go-Back-N")
    parser.add_argument("--CC_MODE", type=int, help="拥塞控制算法,1:DCQCN")
    parser.add_argument("--MON_START", type=int, help="监测开始时间(us), 0 随仿真器启动开始")
    parser.add_argument("--MON_END", type=int, help="监测结束时间(us), 0 随仿真完成而结束")
    parser.add_argument("--QP_MON_INTERVAL", type=int, help="端侧qp相关信息采样间隔(us), 0 关闭采样")
    parser.add_argument("--QLEN_MON_INTERVAL", type=int, help="交换机端口队列采样间隔(us), 0 关闭采样")
    parser.add_argument("--BW_MON_INTERVAL", type=int, help="端侧、交换机吞吐速率采样间隔(us), 0 关闭采样")
    parser.add_argument("--SWITCH_OUTPORT_MON_INTERVAL", type=int, help="交换机出端口选择采样间隔(us), 0 关闭采样")
    parser.add_argument("--APS_SELECTED_MON_INTERVAL", type=int, help="端侧包喷洒路径选择采样间隔(ns), 0 关闭采样")


    args = parser.parse_args()

    cfg = SimAIConfig()
    print("Created runing dir:",args.tag)
    cfg.apply_tag(args.tag, args.base_dir)

    # if args.LB_MODE is not None:
    #     cfg.LB_MODE = args.LB_MODE
    #     print(f"Set cfg.LB_MODE = {args.LB_MODE}")

    # if args. is not None:
    #     cfg. = args.
    #     print(f"Set cfg.B = {args.}")

    # if args. is not None:
    #     cfg. = args.
    #     print(f"Set cfg.B = {args.}")
    # if args. is not None:
    #     cfg. = args.
    #     print(f"Set cfg.B = {args.}")

    # if args. is not None:
    #     cfg. = args.
    #     print(f"Set cfg.B = {args.}")
    
    # if args. is not None:
    #     cfg. = args.
    #     print(f"Set cfg.B = {args.}")

    # if args. is not None:
    #     cfg. = args.
    #     print(f"Set cfg.B = {args.}")
    # if args. is not None:
    #     cfg. = args.
    #     print(f"Set cfg.B = {args.}")

    # if args. is not None:
    #     cfg. = args.
    #     print(f"Set cfg.B = {args.}")

    # if args. is not None:
    #     cfg. = args.
    #     print(f"Set cfg.B = {args.}")

    # if args. is not None:
    #     cfg. = args.
    #     print(f"Set cfg.B = {args.}")
    # if args. is not None:
    #     cfg. = args.
    #     print(f"Set cfg.B = {args.}")

    # if args. is not None:
    #     cfg. = args.
    #     print(f"Set cfg.B = {args.}")
    
    # if args. is not None:
    #     cfg. = args.
    #     print(f"Set cfg.B = {args.}")

    # if args. is not None:
    #     cfg. = args.
    #     print(f"Set cfg.B = {args.}")
    # if args. is not None:
    #     cfg. = args.
    #     print(f"Set cfg.B = {args.}")

    # if args. is not None:
    #     cfg. = args.
    #     print(f"Set cfg.B = {args.}")


    cfg.save(args.config)

