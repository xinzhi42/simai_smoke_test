#!/bin/bash

# input="$1"
# output="$2"

# # 判断参数是否足够
# if [ -z "$input" ] || [ -z "$output" ]; then
#   echo "用法: $0 输入文件 输出文件"
#   exit 1
# fi

# awk '{
#   sum = $6 + $7                      # 当前行第6列+第7列
#   if (NR == 1) {                     # 第一行没有上一行
#     diff = 0
#   } else {
#     diff = sum - prev_sum             # 与上一行求差
#   }
#   prev_sum = sum                      # 保存当前行的和以便下一次使用
#   print $0, diff                      # 输出原行+差值
# }' "$input" > "$output"

# echo "计算完成，结果已保存到: $output"



# #!/bin/bash
# awk '$5==13221 {print}' ../../sjw/simulator/output/HASHTest_one_ring_fct-FatTree_k16_1024g_8gps_400Gbps_H100-ALLREDUCE/fct.txt | sort -k6,6n -k7,7n >> fct_one_ring_sort.txt



#!/bin/bash

input="../../sjw/simulator/output/HASHTest_one_ring_fct-FatTree_k16_1024g_8gps_400Gbps_H100-ALLREDUCE/fct.txt"
output="sorted_fct.txt"

# 1. 按第 5 列分组，不排序，只聚集
tmp="tmp_grouped.txt"

awk '
{
    group[$5] = group[$5] $0 ORS
}
END {
    for (g in group) {
        printf "%s", group[g]
    }
}' "$input" > "$tmp"

# 2. 对分组后的所有数据按第6、第7列排序
sort -k6,6n -k7,7n "$tmp" > "$output"

# rm -f "$tmp"

echo "已生成文件：$output"
