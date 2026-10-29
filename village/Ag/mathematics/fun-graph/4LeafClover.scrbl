#lang scribble/report

@require{../../choices.rkt}
@require{4LeafClover.rkt}

@(require "../../literacy.rkt")

@(require geofun/vector)

@;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
@handbook-root-story{用绝对值喂出来的四叶草曲线}

在物理世界里，对称是一种广泛存在的基本性质。
四叶草莫名其妙成了世界人民熟知的对称杰作，
并被赋予了@emph{信仰}、@emph{希望}、@emph{爱}和@emph{幸运}四重寓意。
那么，数学眼里的四叶草长什么样呢？
@article-desc[#:title "绝对值方程模型"
              #:aha-moment (list "绝对值变量导出对称图像"
                                 "对称性可显著降低运算复杂度"
                                 "对称性可构造巧妙的代数证明")
              #:concepts (list "圆方程" "绝对值" "对称")
              #:literacy (list "符号思维" "概念表征" "几何直观" "逻辑推理") 2
              #:methods (list "数形结合" "代数运算" "等价降次" "平方配凑法") 2
              #:grades (cons 9 12)
              #:timestamp "2026-10-28"
              #:save-as "4LeafClover@2x.png"]

@note-problem{
 【多选】已知曲线@${\Omega: x^2 + y^2 = |x| + |y| \quad (x^2 + y^2 \neq 0)}，
 点@${A(a, b)}在@${\Omega}上，
 @${O}为坐标原点，
 @${B(-2, 0)}，
 则下列说法正确的是@tamer-choice-blank

 @tamer-choices[#:pad:ex '(1.0 0.5)]{
  @para{曲线@${\Omega}关于原点中心对称}
   
  @para{曲线@${\Omega}围成的图形面积是@${\pi + 2}}
  
  @para{@${|a + b + 3|}的最小值是@${\sqrt{2}}}

  @para{若@${x < 0, y > 0}， 则@${\sqrt{5}|AO| - |AB|}的最大值是@${2}}}}

本题的选项设计比较友好，
如果你看到该曲线的方程没有头绪，
直接顺着选项思考即可。
但如果题目不是以选择题形式给出，
而是作为开放性任务来探究曲线@${\Omega}的几何特征呢？

@handbook-scenario{绝对值与曲线的对称性}

曲线@${\Omega}等价于@${|x|^2 + |y|^2 = |x| + |y| \quad (x^2 + y^2 \neq 0)}，这就一目了然了。
当曲线的变量@emph{被且仅被}套上绝对值时，我们可以采取的第一个探究步骤就是帮它脱掉绝对值：@$${
 & x^2 + y^2 = x + y && (x^2 + y^2 \neq 0) \\
 \iff & x^2 + y^2 - x - y = 0 && (x^2 + y^2 \neq 0) \\
 \iff & \left(x - \frac{1}{2}\right)^2 + \left(y - \frac{1}{2}\right)^2 = \frac{1}{2} && (x^2 + y^2 \neq 0)
}
于是，我们发现@emph{生成} @${\Omega} 的原型曲线是一个@emph{
 圆心位于@${(\frac{1}{2}, \frac{1}{2})}、半径为@${\frac{\sqrt{2}}{2}}的
 }圆，注意约束条件@${x^2 + y^2 \neq 0}已排除原点@${O(0, 0)}。

在平面直角坐标系中，
对于任意二元方程@${F(x, y) = 0}，
其解集对应的点集图像可做如下对称变换(@fig-ref{reflection})：
@handbook-itemlist[
 #:style 'compact
 @item{@${F(|x|, y) = 0} 等效于舍弃原图像@${y}轴左侧部分，并就@${y}轴@focus{反射}剩余部分；}
 @item{@${F(x, |y|) = 0} 等效于舍弃原图像@${x}轴下侧部分，并就@${x}轴@focus{反射}剩余部分；}
 @item{@${F(|x|, |y|) = 0} 等效于按任意顺序依次做上述对称变换。}]

@tamer-figure!['reflection @elem{曲线的对称变换}]{
 @para{@(geo-scale circle.plot 0.8) @elem{@${F(x, y) = 0}}}
 @para{@(geo-scale abs-x.plot 0.8) @elem{@${F(|x|, y) = 0}}}
 @para{@(geo-scale abs-y.plot 0.8) @elem{@${F(x, |y|) = 0}}}}

由于@${\Omega}的两个变量都套上了绝对值，@margin-note*{
 @tag:Aok
}其完整图像是由四个@emph{半圆弧}连接而成的闭合曲线。
该曲线同时关于@${x}轴、@${y}轴和原点@${O}对称，
看起来像一株蹩脚的四叶草(@fig-ref{Somega})。

@tamer-figure!['Somega @elem{曲线@${\Omega}的图像看着像蹩脚的四叶草}]{@omega.plot}

由于曲线@${\Omega}独特的对称性，我们优先关注第一象限部分。@margin-note*{
 @tag:Bok
 }易得@${\odot\Theta}与坐标轴的交点分别是@${M(1, 0)}和@${N(0, 1)}，
@${\triangle MON}是等腰直角三角形。
因此，@${\Omega}围成的闭合图形面积是@$${
 S_\Omega & = 4 \left(\frac{1}{2}S_{\odot\Theta} + S_{\triangle MON} \right) \\
   & = 4 \left(\frac{1}{2}\pi r^2 + \frac{1}{2}|OM||ON| \right) \\
   & = 2 \left[\pi \times \left(\frac{\sqrt{2}}{2}\right)^2 + 1 \right] \\
   & = \pi + 2}

@handbook-scenario{动点-定直线距离最值问题}

有了曲线的图像，
接下来可以探究的是@focus{曲线上的点与确定直线}的距离问题。
乍一看，选项C里的命题比较奇怪，
好端端的为啥是 @${|a + b + 3|} 这么个平平无奇的表达式的最小值？

提到绝对值，它必定跟距离有直接关系。
测量距离需要一个基准，
在数轴上，这个基准是一个点；
在平面上，这个基准是一条直线。
因此，式中@${a}和@${b}是动点@${A(a, b)}的坐标，
把它还原成我们熟悉的变量，并@bold{令绝对值内的表达式为0}，
可得到直线方程@${l: x + y + 3 = 0}。

@tamer-figure!['distance @elem{动点-定直线距离最值问题攻略图}]{@distance.plot}

这时候就体现出画图精确的优势了，
直线@${l}和曲线@${\Omega}的位置关系一目了然。@margin-note*{
 @tag:Cbad
 }目测即可断定@${|AP|}就是最短距离，此时@${a = b = -1}。
因此，@${|a + b + 3|}的最小值是@${1}，而非@${\sqrt{2}}。

注意，点@${(x_0, y_0)}到直线@${Ax + By + C = 0}距离是@${
 d = \frac{|Ax_0 + By_0 + C|}{\sqrt{A^2 + B^2}}
 }，选项C的表达式 @${|a + b + 3|} 表示的并非距离本身。

@handbook-scenario{精心构造的数学之美}

D 选项一看就让人头大，如果真实的考试要求你计算最大值，直接弃权吧。
从结果反推出的攻略图(@fig-ref{lin2dots})看，
虽然@${A'}点的坐标人畜无害，
但绝对不是可以简单预设的特殊点。
而作为选择题，它的证明过程极具美感。
准备好了吗？

@tamer-figure!['lin2dots @elem{选项D攻略图}]{@lin2dots.plot}

首先，依旧还是利用对称性把第二象限的距离关系转移到第一象限(@fig-ref{lin2dots})。
选项D等价于：@emph{点@${A(a, b)}在曲线@${\Omega}的第一象限，已知@${O(0, 0)}、@${B(2, 0)}，
 求证：@${\sqrt{5}|AO| - |AB| \leq 2}}。

@margin-note*{@tag:Dok}
@note-proof{
 在第一象限，已知曲线@${\Omega: x^2 + y^2 = x + y}，则@$${
  |AO| & = \sqrt{a^2 + b^2} \\
  |AB| & = \sqrt{(a - 2)^2 + b^2}
 }
 两边平方并利用曲线方程得到等价的@emph{二次式}和@emph{一次式}：@$${
  |AO|^2 & = a^2 + b^2 = a + b \\
  |AB|^2 & = a^2 - 4a + 4 + b^2 = b - 3a + 4
 }
 原式移项并两边平方：@$${
  & \sqrt{5}|AO| - |AB| \leq 2 \\
  \iff & (\sqrt{5}|AO|)^2 \leq (|AB| + 2)^2 \\
  \iff & 5|AO|^2 \leq |AB|^2 + 4|AB| + 4
 }
 花点耐心用@emph{一次式}替换掉@${|AO|^2}和@${|AB|^2}可以得到一个很清爽的不等式：
 @$${2a + b - 2 \leq |AB|
 }
 若@${2a + b - 2 < 0}，不等式显然成立；@linebreak[]
 若@${2a + b - 2 \geq 0}，则再次两边平方去掉@${|AB|}：@$${
  & (2a + b - 2)^2 \leq |AB|^2 \\
  \iff & 4a^2 + 4ab + b^2 - 4(2a + b) + 4 \leq b - 3a + 4 \\
  \iff & 4a^2 + 4ab + b^2 - 5(a + b) \leq 0
 }
 这一次，我们要利用曲线方程@emph{升次}，
 从而构造出一个完全平方式：@$${
  & 4a^2 + 4ab + b^2 - 5(a + b) \leq 0 \\
  \iff & 4a^2 + 4ab + b^2 - 5(a^2 + b^2) \leq 0 \\
  \iff & (a - 2b)^2 \geq 0
}}

证毕。由上述完全平方式可知，当@${a = 2b}时存在最大值，
由此可以进一步计算出@${A}点坐标是@${\left(\frac{6}{5}, \frac{3}{5}\right)}。
你可以试试直接在第二象限证明原不等式。

本次证明的精髓在于@focus{利用曲线方程关于@${y = x}的对称性游刃有余地升次和降次}。
表面看是在费劲地处理不等式，实际上是在听@emph{出题人}讲曲线的对称故事。
愿你能从中感受到几何与代数的统一美。

@handbook-reference[]
