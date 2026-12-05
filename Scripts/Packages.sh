#!/bin/bash
# ============================================================
#  DaeWRT-CI — 第三方套件（裸版）
#  覆蓋原檔： Scripts/Packages.sh
#
#  原檔會 clone 二十幾個倉庫（五套主題、homeproxy、momo、nikki、daed、
#  mosdns、qbittorrent、openlist2、easytier、vnt、netspeedtest…）。
#  裸版：一個都不 clone。
#  要恢復某個包時，把對應的 UPDATE_PACKAGE 那行放回來即可。
# ============================================================

UPDATE_PACKAGE() {
	local PKG_NAME=$1
	local PKG_REPO=$2
	local PKG_BRANCH=$3
	local PKG_SPECIAL=$4
	local PKG_LIST=("$PKG_NAME" $5)
	local REPO_NAME=${PKG_REPO#*/}

	echo " "

	for NAME in "${PKG_LIST[@]}"; do
		echo "Search directory: $NAME"
		local FOUND_DIRS=$(find ../feeds/luci/ ../feeds/packages/ -maxdepth 3 -type d -iname "*$NAME*" 2>/dev/null)
		if [ -n "$FOUND_DIRS" ]; then
			while read -r DIR; do
				rm -rf "$DIR"
				echo "Delete directory: $DIR"
			done <<< "$FOUND_DIRS"
		else
			echo "Not fonud directory: $NAME"
		fi
	done

	git clone --depth=1 --single-branch --branch $PKG_BRANCH "https://github.com/$PKG_REPO.git"

	if [[ "$PKG_SPECIAL" == "pkg" ]]; then
		find ./$REPO_NAME/*/ -maxdepth 3 -type d -iname "*$PKG_NAME*" -prune -exec cp -rf {} ./ \;
		rm -rf ./$REPO_NAME/
	elif [[ "$PKG_SPECIAL" == "name" ]]; then
		mv -f $REPO_NAME $PKG_NAME
	fi
}

# ---------- 不再 clone 任何第三方包 ----------
# 主題：只用 feeds 裡自帶的 luci-theme-bootstrap
# eSIM：整套移除（lpac + luci-app-epm）

# 私有擴展（沒有這個檔也沒關係）
if [ -f "$GITHUB_WORKSPACE/Scripts/PRIVATE.sh" ]; then
	source "$GITHUB_WORKSPACE/Scripts/PRIVATE.sh"
fi
