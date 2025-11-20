# #!/bin/bash

# input="./sorted_fct.txt"

# prev_sum=-1
# line_number=0

# while read -r c1 c2 c3 c4 c5 c6 c7 rest; do
#     line_number=$((line_number + 1))
#     sum=$((c6 + c7))

#     if [ $prev_sum -ne -1 ] && [ $sum -lt $prev_sum ]; then
#         echo " 第 $line_number 行违反单调递增：当前和 $sum <= 上一个和 $prev_sum"
#         # exit 1
#     fi

#     prev_sum=$sum
# done < "$input"

# echo " 所有行的 (第6列 + 第7列) 均严格单调递增！"



#!/bin/bash
input="./sorted_fct.txt"

prev_val=-1
line_number=0

while read -r c1 c2 c3 c4 c5 c6 c7 rest; do
    line_number=$((line_number + 1))
    current=$c5

    # 如果当前值小于前一个值，就违反非严格单增
    if [ $prev_val -ne -1 ] && [ $current -lt $prev_val ]; then
        echo " 第 $line_number 行违反非严格单增：当前值 $current < 上一个值 $prev_val"
        # exit 1
    fi

    prev_val=$current
done < "$input"

echo " 第五列所有行均非严格单增（可相等或递增）！"


# #!/bin/bash
# input="sorted_fct.txt"

# # 按第五列排序并计数，然后格式化输出
# awk '{print $5}' "$input" | sort -n | uniq -c | awk '{printf "第五列=%s 的行数: %s\n", $2, $1}'

