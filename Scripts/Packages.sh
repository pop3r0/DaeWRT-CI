#!/bin/bash
# ============================================================
#  DaeWRT-CI — 第三方套件精簡版
#  覆蓋原檔： Scripts/Packages.sh
#
#  原檔會 clone 二十幾個倉庫：argon/kucat/noobwrt/shadcn/fluent 五套主題、
#  homeproxy、momo、nikki、daed、mosdns、qbittorrent、openlist2、easytier、
#  vnt、netspeedtest、diskman…  這就是「臃腫」的主要來源，全部砍掉。
#  只留 Aurora 主題 + eSIM 前端。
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

# ---------- 需求 3：Aurora 主題（含設定頁）----------
UPDATE_PACKAGE "aurora" "eamonxg/luci-theme-aurora" "master"
UPDATE_PACKAGE "aurora-config" "eamonxg/luci-app-aurora-config" "master"

# ---------- 需求 1：eSIM 前端（lpac 核心在 packages feed 裡，不用 clone）----------
UPDATE_PACKAGE "luci-app-epm" "stich86/luci-app-epm" "main"

# 私有擴展（沒有這個檔也沒關係）
if [ -f "$GITHUB_WORKSPACE/Scripts/PRIVATE.sh" ]; then
	source "$GITHUB_WORKSPACE/Scripts/PRIVATE.sh"
fi
