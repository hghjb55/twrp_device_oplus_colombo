#!/bin/bash
COLOMBO_TREE="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" && pwd)"

# ramdisk 内容直接在 recovery/root（标准布局），不需要 staging。
# 唯一必须做的：删掉原厂 ColorOS 的 init.rc，否则它会顶掉 TWRP 自己的 init.rc。
if [ -f "$COLOMBO_TREE/recovery/root/init.rc" ]; then
    rm -f "$COLOMBO_TREE/recovery/root/init.rc"
    echo "colombo: removed stock init.rc from recovery/root"
fi
