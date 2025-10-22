#!/usr/bin/env bash


#!/usr/bin/env bash
# 功能：重复执行 4 次 SimAI 仿真，每次修改 APS_INDICATOR_MASK

BASE_DIR="/home/dell/sjw/simulator/output"
SIM_DIR="/home/dell/sjw/simulator"
CONFIG_SCRIPT="/home/dell/ghx/getConfig.py"
SIM_EXEC="$SIM_DIR/bin/SimAI_simulator"

# 使用相同的 workload 和 network
WORKLOAD_NAME="ALLREDUCE.txt"
NETWORK_NAME="FatTree_k16_1024g_8gps_400Gbps_H100"

# APS_INDICATOR_MASK 的 7 组取值（按需修改）
APS_MASKS=(1 2 4 3 5 6 7)

#=============================
#顺序运行 7 次仿真
#=============================
for i in $(seq 0 6); do
    TAG="smoke_test_$((i+1))"
    OUT_DIR="$BASE_DIR/$TAG"
    CONF_FILE="$OUT_DIR/SimAI.conf"
    WORKLOAD="$OUT_DIR/$WORKLOAD_NAME"
    NETWORK="$OUT_DIR/$NETWORK_NAME"

    echo "============================="
    echo " 开始第 $((i+1)) 次仿真"
    echo " TAG: $TAG"
    echo " APS_INDICATOR_MASK: ${APS_MASKS[$i]}"
    echo "============================="

    # 1. 生成配置
    mkdir -p "$OUT_DIR"
    python3 "$CONFIG_SCRIPT" --tag "$TAG" --base_dir "$BASE_DIR" --config "$OUT_DIR/simai_config.cfg" || exit 1
    cp "$OUT_DIR/simai_config.cfg" "$CONF_FILE"

    # 2. 拷贝输入文件
    cp "$SIM_DIR/workload/$WORKLOAD_NAME" "$OUT_DIR/"
    cp "$SIM_DIR/topology/$NETWORK_NAME" "$OUT_DIR/"

    if [ "$i" -lt 4 ]; then
        if grep -q "^BUFFER_SIZE" "$CONF_FILE"; then
            sed -i "s/^BUFFER_SIZE.*/BUFFER_SIZE 32/" "$CONF_FILE"
        else
            echo "error:::BUFFER_SIZE 32" 
        fi
    fi

    # 3. 修改配置文件中的 APS_INDICATOR_MASK
    if grep -q "^APS_INDICATOR_MASK" "$CONF_FILE"; then
        sed -i "s/^APS_INDICATOR_MASK.*/APS_INDICATOR_MASK ${APS_MASKS[$i]}/" "$CONF_FILE"
    else
        echo "error:::APS_INDICATOR_MASK ${APS_MASKS[$i]}" 
    fi

    if grep -q "^LB_MODE" "$CONF_FILE"; then
        # 若已存在，则替换为 1
        sed -i 's/^LB_MODE.*/LB_MODE 1/' "$CONF_FILE"
    else
        echo "error:::LB_MODE 1"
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


TAG="smoke_test_8"
OUT_DIR="$BASE_DIR/$TAG"
CONF_FILE="$OUT_DIR/SimAI.conf"
WORKLOAD="$OUT_DIR/$WORKLOAD_NAME"
NETWORK="$OUT_DIR/$NETWORK_NAME"

echo "============================="
echo " 开始第8次仿真：MAX_OOO_SIZE = 0"
echo "============================="

# 1. 生成配置
mkdir -p "$OUT_DIR"
python3 "$CONFIG_SCRIPT" --tag "$TAG" --base_dir "$BASE_DIR" --config "$OUT_DIR/simai_config.cfg" || exit 1
cp "$OUT_DIR/simai_config.cfg" "$CONF_FILE"

# 2. 拷贝输入文件
cp "$SIM_DIR/workload/$WORKLOAD_NAME" "$OUT_DIR/"
cp "$SIM_DIR/topology/$NETWORK_NAME" "$OUT_DIR/"

# 3. 修改 MAX_OOO_SIZE 为 0
if grep -q "^MAX_OOO_SIZE" "$CONF_FILE"; then
    sed -i "s/^MAX_OOO_SIZE.*/MAX_OOO_SIZE 0/" "$CONF_FILE"
else
    echo "error:::MAX_OOO_SIZE 0"
fi

if grep -q "^LB_MODE" "$CONF_FILE"; then
    # 若已存在，则替换为 1
    sed -i 's/^LB_MODE.*/LB_MODE 1/' "$CONF_FILE"
else
    echo "error:::LB_MODE 1"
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
  "high_load.txt"
)
for i in $(seq 0 4); do
    TAG="smoke_test_extra_$((i+9))"
    OUT_DIR="$BASE_DIR/$TAG"
    CONF_FILE="$OUT_DIR/SimAI.conf"
    WORKLOAD_NAME="${WORKLOADS_EXTRA[$i]}"
    WORKLOAD="$OUT_DIR/$WORKLOAD_NAME"
    NETWORK="$OUT_DIR/$NETWORK_NAME"

    echo "============================="
    echo " 开始第 $((i+9)) 次仿真"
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

    # 3. 执行仿真
    AS_SEND_LAT=3 "$SIM_EXEC" -t 8 \
        -w "$WORKLOAD" \
        -n "$NETWORK" \
        -c "$CONF_FILE" \
        > "$OUT_DIR/output.log" 2>&1

    echo "第 $((i+9)) 次仿真完成 (日志: $OUT_DIR/run.log)"
done


TAG="smoke_test_extra_14"
OUT_DIR="$BASE_DIR/$TAG"
CONF_FILE="$OUT_DIR/SimAI.conf"
WORKLOAD="$OUT_DIR/high_load.txt"
NETWORK="$OUT_DIR/$NETWORK_NAME"

echo "============================="
echo " 开始第14次仿真：high_load"
echo "============================="

# 1. 生成配置
mkdir -p "$OUT_DIR"
python3 "$CONFIG_SCRIPT" --tag "$TAG" --base_dir "$BASE_DIR" --config "$OUT_DIR/simai_config.cfg" || exit 1
cp "$OUT_DIR/simai_config.cfg" "$CONF_FILE"

# 2. 拷贝输入文件
cp "$SIM_DIR/workload/high_load.txt" "$OUT_DIR/"
cp "$SIM_DIR/topology/$NETWORK_NAME" "$OUT_DIR/"

if grep -q "^LB_MODE" "$CONF_FILE"; then
    # 若已存在，则替换为 1
    sed -i 's/^LB_MODE.*/LB_MODE 1/' "$CONF_FILE"
else
    echo "error:::LB_MODE 1"
fi
if grep -q "^CC_MODE" "$CONF_FILE"; then
    # 若已存在，则替换为 1
    sed -i 's/^CC_MODE.*/CC_MODE 0/' "$CONF_FILE"
else
    echo "error:::CC_MODE 0"
fi

# 4. 运行仿真
echo "启动仿真：$TAG ..."
AS_SEND_LAT=3 "$SIM_EXEC" -t 16 \
    -w "$WORKLOAD" \
    -n "$NETWORK" \
    -c "$CONF_FILE" \
    > "$OUT_DIR/output.log" 2>&1

echo "================end smoke test=============="


# echo "=======PPT test========="

# TAG="APS_test_1"
# OUT_DIR="$BASE_DIR/$TAG"
# CONF_FILE="$OUT_DIR/SimAI.conf"
# WORKLOAD="$OUT_DIR/$WORKLOAD_NAME"
# NETWORK="$OUT_DIR/$NETWORK_NAME"

# echo "============================="
# echo " 开始第APS_test_1：MAX_OOO_SIZE = 0"
# echo "============================="

# # 1. 生成配置
# mkdir -p "$OUT_DIR"
# python3 "$CONFIG_SCRIPT" --tag "$TAG" --base_dir "$BASE_DIR" --config "$OUT_DIR/simai_config.cfg" || exit 1
# cp "$OUT_DIR/simai_config.cfg" "$CONF_FILE"

# # 2. 拷贝输入文件
# cp "$SIM_DIR/workload/$WORKLOAD_NAME" "$OUT_DIR/"
# cp "$SIM_DIR/topology/$NETWORK_NAME" "$OUT_DIR/"

# # 3. 修改 MAX_OOO_SIZE 为 0
# if grep -q "^MAX_OOO_SIZE" "$CONF_FILE"; then
#     sed -i "s/^MAX_OOO_SIZE.*/MAX_OOO_SIZE 0/" "$CONF_FILE"
# else
#     echo "error:::MAX_OOO_SIZE 0"
# fi

# if grep -q "^LB_MODE" "$CONF_FILE"; then
#     # 若已存在，则替换为 1
#     sed -i 's/^LB_MODE.*/LB_MODE 1/' "$CONF_FILE"
# else
#     echo "error:::LB_MODE 1"
# fi

# # 4. 运行仿真
# echo "启动仿真：$TAG ..."
# AS_SEND_LAT=3 "$SIM_EXEC" -t 16 \
#     -w "$WORKLOAD" \
#     -n "$NETWORK" \
#     -c "$CONF_FILE" \
#     > "$OUT_DIR/output.log" 2>&1


# TAG="APS_test_2"
# OUT_DIR="$BASE_DIR/$TAG"
# CONF_FILE="$OUT_DIR/SimAI.conf"
# WORKLOAD="$OUT_DIR/high_load.txt"
# NETWORK="$OUT_DIR/$NETWORK_NAME"

# echo "============================="
# echo " 开始第APS_test_2：highload.txt"
# echo "============================="

# # 1. 生成配置
# mkdir -p "$OUT_DIR"
# python3 "$CONFIG_SCRIPT" --tag "$TAG" --base_dir "$BASE_DIR" --config "$OUT_DIR/simai_config.cfg" || exit 1
# cp "$OUT_DIR/simai_config.cfg" "$CONF_FILE"

# # 2. 拷贝输入文件
# cp "$SIM_DIR/workload/high_load.txt" "$OUT_DIR/"
# cp "$SIM_DIR/topology/$NETWORK_NAME" "$OUT_DIR/"

# # 3. 修改 MAX_OOO_SIZE 为 0
# if grep -q "^MAX_OOO_SIZE" "$CONF_FILE"; then
#     sed -i "s/^MAX_OOO_SIZE.*/MAX_OOO_SIZE 64/" "$CONF_FILE"
# else
#     echo "error:::MAX_OOO_SIZE 64"
# fi

# if grep -q "^LB_MODE" "$CONF_FILE"; then
#     # 若已存在，则替换为 1
#     sed -i 's/^LB_MODE.*/LB_MODE 1/' "$CONF_FILE"
# else
#     echo "error:::LB_MODE 1"
# fi

# # 4. 运行仿真
# echo "启动仿真：$TAG ..."
# AS_SEND_LAT=3 "$SIM_EXEC" -t 16 \
#     -w "$WORKLOAD" \
#     -n "$NETWORK" \
#     -c "$CONF_FILE" \
#     > "$OUT_DIR/output.log" 2>&1


# TAG="HASH_test_4"
# OUT_DIR="$BASE_DIR/$TAG"
# CONF_FILE="$OUT_DIR/SimAI.conf"
# WORKLOAD="$OUT_DIR/$WORKLOAD_NAME"
# NETWORK="$OUT_DIR/$NETWORK_NAME"

# echo "============================="
# echo " 开始第HASH_test_4：LB_MODE = 3"
# echo "============================="

# # 1. 生成配置
# mkdir -p "$OUT_DIR"
# python3 "$CONFIG_SCRIPT" --tag "$TAG" --base_dir "$BASE_DIR" --config "$OUT_DIR/simai_config.cfg" || exit 1
# cp "$OUT_DIR/simai_config.cfg" "$CONF_FILE"

# # 2. 拷贝输入文件
# cp "$SIM_DIR/workload/$WORKLOAD_NAME" "$OUT_DIR/"
# cp "$SIM_DIR/topology/$NETWORK_NAME" "$OUT_DIR/"

# # # 3. 修改 MAX_OOO_SIZE 为 0
# # if grep -q "^HASH_TYPE" "$CONF_FILE"; then
# #     sed -i "s/^HASH_TYPE.*/HASH_TYPE 3/" "$CONF_FILE"
# # else
# #     echo "error:::HASH_TYPE 3"
# # fi

# if grep -q "^LB_MODE" "$CONF_FILE"; then
#     # 若已存在，则替换为 1
#     sed -i 's/^LB_MODE.*/LB_MODE 3/' "$CONF_FILE"
# else
#     echo "error:::LB_MODE 0"
# fi

# # 4. 运行仿真
# echo "启动仿真：$TAG ..."
# AS_SEND_LAT=3 "$SIM_EXEC" -t 16 \
#     -w "$WORKLOAD" \
#     -n "$NETWORK" \
#     -c "$CONF_FILE" \
#     > "$OUT_DIR/output.log" 2>&1

# echo "=======end PPT test========="