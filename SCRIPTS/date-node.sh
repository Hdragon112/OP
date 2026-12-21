#!/bin/bash
## 安装npm
## 安装 lunar-javascript
## npm install lunar-javascript
export TZ=Asia/Shanghai

TARGET_FILE="feeds/noodles8/apps/autocore-arm/files/generic/10_system.js"

RESULT=$(node -e "
const { Solar } = require('lunar-javascript');
const now = new Date();
const s = Solar.fromDate(now);
const lunar = s.getLunar();

const ganZhi = lunar.getYearInGanZhiByLiChun();
const sx = lunar.getYearShengXiaoByLiChun();
const emojiMap = {
  '鼠':'🐭','牛':'🐮','虎':'🐯','兔':'🐰','龙':'🐉','蛇':'🐍',
  '马':'🐎','羊':'🐑','猴':'🐒','鸡':'🐔','狗':'🐶','猪':'🐷'
};
const sxEmoji = emojiMap[sx] || '';
const monthStr = lunar.getMonthInChinese() + '月';
const A_FINAL = ganZhi + sx + sxEmoji + '年 ' + monthStr + lunar.getDayInChinese();

let term = lunar.getJieQi();
if (!term) {
  term = lunar.getPrevJieQi(true).getName();
}
const SolarTerm = ['小寒','大寒','立春','雨水','惊蛰','春分','清明','谷雨','立夏','小满','芒种','夏至','小暑','大暑','立秋','处暑','白露','秋分','寒露','霜降','立冬','小雪','大雪','冬至'];
const EmojiPre = ['❄️','🧊','🌱','💦','⚡','🌤️','🌷','🌧️','🌻','🌾','🌿','☀️','🔥','🥵','🍃','🌬️','💧','🍂','🍁','🧊','🌨️','❄️','☃️','🌙'];
const EmojiSuf = ['⛄','❄️','🌳','💧','🐛','🕊️','🪁','🌱','☀️','🥜','🌾','🔥','🥵','🌞','🍂','🍃','🌫️','🍁','💧','🧊','🥶','⛄','❄️','❄️'];
const tIdx = SolarTerm.indexOf(term);
const ePre = EmojiPre[tIdx] ?? '';
const eSuf = EmojiSuf[tIdx] ?? '';
const B_VALUE = ePre + term + eSuf;

const C_VALUE = s.toYmd().replace(/-/g, '.');

console.log(A_FINAL + '|' + B_VALUE + '|' + C_VALUE);
")

A_VALUE=$(echo "$RESULT" | awk -F'|' '{print $1}')
B_VALUE=$(echo "$RESULT" | awk -F'|' '{print $2}')
C_VALUE=$(echo "$RESULT" | awk -F'|' '{print $3}')

echo -e "\n-------------------------------------"
echo -e " AAAA = $A_VALUE"
echo -e " BBBB = $B_VALUE"
echo -e " CCCC = $C_VALUE"
echo -e "-------------------------------------"

if [ -f "$TARGET_FILE" ]; then
  sed -i "s~AAAA~${A_VALUE}~g" "$TARGET_FILE"
  sed -i "s~BBBB~${B_VALUE}~g" "$TARGET_FILE"
  sed -i "s~CCCC~${C_VALUE}~g" "$TARGET_FILE"
  echo -e "\n✅ 替换完成"
else
  echo -e "\n❌ 文件不存在：$TARGET_FILE，请核对执行目录！"
  exit 1
fi
