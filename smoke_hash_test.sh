#!/usr/bin/env bash


#!/usr/bin/env bash
# 功能：重复执行 4 次 SimAI 仿真，每次修改 HASH_TYPE

BASE_DIR="/home/dell/sjw/simulator/output"
SIM_DIR="/home/dell/sjw/simulator"
CONFIG_SCRIPT="/home/dell/ghx/getConfig.py"
SIM_EXEC="$SIM_DIR/bin/SimAI_simulator"

# 使用相同的 workload 和 network
WORKLOAD_NAME="ALLREDUCE.txt"
NETWORK_NAME="FatTree_k16_1024g_8gps_400Gbps_H100"

# HASH_TYPE 的 4 组取值（按需修改）
HASH_TYPE=(1 2 3)

# =============================
# 顺序运行 3 次仿真
# =============================
for i in $(seq 0 2); do
    TAG="smoke_hash_test_$((i+1))"
    OUT_DIR="$BASE_DIR/$TAG"
    CONF_FILE="$OUT_DIR/SimAI.conf"
    WORKLOAD="$OUT_DIR/$WORKLOAD_NAME"
    NETWORK="$OUT_DIR/$NETWORK_NAME"

    echo "============================="
    echo " 开始第 $((i+1)) 次仿真"
    echo " TAG: $TAG"
    echo " HASH_TYPE: ${HASH_TYPE[$i]}"
    echo "============================="

    # 1. 生成配置
    mkdir -p "$OUT_DIR"
    python3 "$CONFIG_SCRIPT" --tag "$TAG" --base_dir "$BASE_DIR" --config "$OUT_DIR/simai_config.cfg" || exit 1
    cp "$OUT_DIR/simai_config.cfg" "$CONF_FILE"

    # 2. 拷贝输入文件
    cp "$SIM_DIR/workload/$WORKLOAD_NAME" "$OUT_DIR/"
    cp "$SIM_DIR/topology/$NETWORK_NAME" "$OUT_DIR/"

    # 3. 修改配置文件中的 HASH_TYPE
    if grep -q "^HASH_TYPE" "$CONF_FILE"; then
        sed -i "s/^HASH_TYPE.*/HASH_TYPE ${HASH_TYPE[$i]}/" "$CONF_FILE"
    else
        echo "error:::HASH_TYPE ${HASH_TYPE[$i]}" 
    fi

    if grep -q "^LB_MODE" "$CONF_FILE"; then
        # 若已存在，则替换为 1
        sed -i 's/^LB_MODE.*/LB_MODE 0/' "$CONF_FILE"
    else
        echo "error:::LB_MODE 0"
    fi

    # 4. 执行仿真（顺序执行，无 &）
    echo "启动仿真：$TAG ..."
    AS_SEND_LAT=3 "$SIM_EXEC" -t 16 \
        -w "$WORKLOAD" \
        -n "$NETWORK" \
        -c "$CONF_FILE" \
        > "$OUT_DIR/output.log" 2>&1

    echo "第 $((i+1)) 次仿真完成 (日志: $OUT_DIR/output.log)"
    echo
done


TAG="smoke_hash_test_4"
OUT_DIR="$BASE_DIR/$TAG"
CONF_FILE="$OUT_DIR/SimAI.conf"
WORKLOAD="$OUT_DIR/$WORKLOAD_NAME"
NETWORK="$OUT_DIR/$NETWORK_NAME"

echo "============================="
echo " 开始第4次仿真：LB_MODE = 3"
echo "============================="

# 1. 生成配置
mkdir -p "$OUT_DIR"
python3 "$CONFIG_SCRIPT" --tag "$TAG" --base_dir "$BASE_DIR" --config "$OUT_DIR/simai_config.cfg" || exit 1
cp "$OUT_DIR/simai_config.cfg" "$CONF_FILE"

# 2. 拷贝输入文件
cp "$SIM_DIR/workload/$WORKLOAD_NAME" "$OUT_DIR/"
cp "$SIM_DIR/topology/$NETWORK_NAME" "$OUT_DIR/"


if grep -q "^LB_MODE" "$CONF_FILE"; then
    # 若已存在，则替换为 1
    sed -i 's/^LB_MODE.*/LB_MODE 3/' "$CONF_FILE"
else
    echo "error:::LB_MODE 3"
fi

# 4. 运行仿真
echo "启动仿真：$TAG ..."
AS_SEND_LAT=3 "$SIM_EXEC" -t 16 \
    -w "$WORKLOAD" \
    -n "$NETWORK" \
    -c "$CONF_FILE" \
    > "$OUT_DIR/output.log" 2>&1


WORKLOADS_EXTRA=(
  "ALLGATHER.txt"
  "ALLGATHER_DP_EP.txt"
  "REDUCESCATTER.txt"
  "REDUCESCATTER_DP_EP.txt"
)
for i in $(seq 0 3); do
    TAG="smoke_hash_test_extra_$((i+5))"
    OUT_DIR="$BASE_DIR/$TAG"
    CONF_FILE="$OUT_DIR/SimAI.conf"
    WORKLOAD_NAME="${WORKLOADS_EXTRA[$i]}"
    WORKLOAD="$OUT_DIR/$WORKLOAD_NAME"
    NETWORK="$OUT_DIR/$NETWORK_NAME"

    echo "============================="
    echo " 开始第 $((i+5)) 次仿真"
    echo " TAG: $TAG"
    echo " WORKLOAD: $WORKLOAD_NAME"
    echo "============================="

    # 1. 生成独立配置文件
    mkdir -p "$OUT_DIR"
    python3 "$CONFIG_SCRIPT" --tag "$TAG" --base_dir "$BASE_DIR" --config "$OUT_DIR/simai_config.cfg" || exit 1
    cp "$OUT_DIR/simai_config.cfg" "$CONF_FILE"

    # 2. 拷贝输入文件
    cp "$SIM_DIR/workload/$WORKLOAD_NAME" "$OUT_DIR/"
    cp "$SIM_DIR/topology/$NETWORK_NAME" "$OUT_DIR/"

    if grep -q "^HASH_TYPE" "$CONF_FILE"; then
        sed -i "s/^HASH_TYPE.*/HASH_TYPE 1/" "$CONF_FILE"
    else
        echo "error:::HASH_TYPE 1" 
    fi

    if grep -q "^LB_MODE" "$CONF_FILE"; then
        # 若已存在，则替换为 1
        sed -i 's/^LB_MODE.*/LB_MODE 0/' "$CONF_FILE"
    else
        echo "error:::LB_MODE 0"
    fi

    # 3. 执行仿真
    AS_SEND_LAT=3 "$SIM_EXEC" -t 16 \
        -w "$WORKLOAD" \
        -n "$NETWORK" \
        -c "$CONF_FILE" \
        > "$OUT_DIR/output.log" 2>&1

    echo "第 $((i+5)) 次仿真完成 (日志: $OUT_DIR/output.log)"
done


TAG="LETFLOW_test_1"
OUT_DIR="$BASE_DIR/$TAG"
CONF_FILE="$OUT_DIR/SimAI.conf"
WORKLOAD="$OUT_DIR/$WORKLOAD_NAME"
NETWORK="$OUT_DIR/$NETWORK_NAME"

echo "============================="
echo " 开始第9次仿真：LB_MODE = 4"
echo "============================="

# 1. 生成配置
mkdir -p "$OUT_DIR"
python3 "$CONFIG_SCRIPT" --tag "$TAG" --base_dir "$BASE_DIR" --config "$OUT_DIR/simai_config.cfg" || exit 1
cp "$OUT_DIR/simai_config.cfg" "$CONF_FILE"

# 2. 拷贝输入文件
cp "$SIM_DIR/workload/$WORKLOAD_NAME" "$OUT_DIR/"
cp "$SIM_DIR/topology/$NETWORK_NAME" "$OUT_DIR/"


if grep -q "^LB_MODE" "$CONF_FILE"; then
    sed -i 's/^LB_MODE.*/LB_MODE 4/' "$CONF_FILE"
else
    echo "error:::LB_MODE 4"
fi

# 4. 运行仿真
echo "启动仿真：$TAG ..."
AS_SEND_LAT=3 "$SIM_EXEC" -t 16 \
    -w "$WORKLOAD" \
    -n "$NETWORK" \
    -c "$CONF_FILE" \
    > "$OUT_DIR/output.log" 2>&1


TAG="FLOWCLA_test_1"
OUT_DIR="$BASE_DIR/$TAG"
CONF_FILE="$OUT_DIR/SimAI.conf"
WORKLOAD="$OUT_DIR/$WORKLOAD_NAME"
NETWORK="$OUT_DIR/$NETWORK_NAME"

echo "============================="
echo " 开始第10次仿真：MIX_LB_RATIO=0.5"
echo "============================="

# 1. 生成配置
mkdir -p "$OUT_DIR"
python3 "$CONFIG_SCRIPT" --tag "$TAG" --base_dir "$BASE_DIR" --config "$OUT_DIR/simai_config.cfg" || exit 1
cp "$OUT_DIR/simai_config.cfg" "$CONF_FILE"

# 2. 拷贝输入文件
cp "$SIM_DIR/workload/$WORKLOAD_NAME" "$OUT_DIR/"
cp "$SIM_DIR/topology/$NETWORK_NAME" "$OUT_DIR/"

if grep -q "^LB_MODE" "$CONF_FILE"; then
    sed -i 's/^LB_MODE.*/LB_MODE 1/' "$CONF_FILE"
else
    echo "error:::LB_MODE 1"
fi

if grep -q "^MIX_LB_RATIO" "$CONF_FILE"; then
    sed -i 's/^MIX_LB_RATIO.*/MIX_LB_RATIO 0.5/' "$CONF_FILE"
else
    echo "error:::MIX_LB_RATIO 0.5"
fi

# 4. 运行仿真
echo "启动仿真：$TAG ..."
AS_SEND_LAT=3 "$SIM_EXEC" -t 16 \
    -w "$WORKLOAD" \
    -n "$NETWORK" \
    -c "$CONF_FILE" \
    > "$OUT_DIR/output.log" 2>&1





echo "================end smoke hsah test=============="