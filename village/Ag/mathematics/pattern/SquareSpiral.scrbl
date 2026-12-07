#lang scribble/report

@(require "../../literacy.rkt")

@require{SquareSpiral.rkt}

@(require geofun/vector)

@;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
@handbook-root-story{用索引数阵秒杀螺旋填数游戏}

自习课做完作业没事干，
或者老师在上面开班会、你在下面打哈欠。
怎么把这些时间用得更有价值呢？
不少数学家前辈也有这个困扰，
他们嫌开会无聊时，就会在纸上玩填数游戏。
有时候还真就让他们发现了不少关于数字的有趣规律。
@article-desc[#:title "索引数阵模型"
              #:disciplines (list "数学" "计算机科学")
              #:concepts (list "数列生成器" "平方数")
              #:literacy (list "数学抽象" "概念表征" "空间观念" "分类讨论") 2
              #:methods (list "数形结合" "代数运算" "问题降维" "穷举") 2
              #:grades (cons 6 12)
              #:timestamp "2026-10-17"
              #:save-as "SquareSpiral@2x.png"
              #:aha-moment (list "穷举看着笨，但胜在有效"
                                 "索引是数列的操作手柄"
                                 "聚焦索引才能看清骨架")]

@note-problem[
 #:figure% 0.2
 #:figure @(geo-scale (note-original-snake-matrix 4 odd-seq) 1.0)]{
 把从@${1}开始的连续奇数按右图所示的规律排列。@linebreak[]
 例如，位于第@${4}行第@${3}列的数是@${27}，@linebreak[]
 则位于第@${11}行第@${2}列的数是 ___。}

本题是在@emph{数字规律}的基础上叠加了正方形数阵的@emph{空间排布}，
在奥数和信奥的基础题库里出现比较频繁。
在引入硬核知识之前，
普通攻略建议读者先尝试给原始数阵增加几圈，
优先关注对角线上的@emph{数列}。

@note-solution{
 观察发现，本题中的奇数@tech{数列}像贪吃蛇一样不断折叠在正方形网格里：
 @centered{@(note-snake-matrix 8 odd-seq #:size 36.0)}
 花点耐心多写几圈之后可以确认对角线@tech{数列}的规律是相邻两个数的差依次递增@${4}：
 @(note-snake-matrix-diagonal 11 odd-seq)。
 对角线@tech{数列}的第@${11}个数即是第@${11}行第@${11}列的数，
 又因为奇数行的数从左往右递增，所以位于第@${11}行第@${2}列的数是
 @${221 - 2 \times (11 - 2) = 203}。
}

像这样把数阵一个一个写出来的方法叫做@emph{穷举法}，是种@emph{暴力破解}方法。
但它经常是唯一的选项，因为此类填数游戏的初衷就是@focus{尝试用更直观的方式探索出数字之间的规律}。

穷举法的缺点也很明显，不仅浪费时间，而且写着写着就会出现笔误。
说出来你可能不信，能够在不经训练的情况下一口气写出几百个连续自然数还不出错的人凤毛麟角。

再者，对于年级较低的读者来说，对角线的规律本身就是难点。
所以，我们需要探索另一种更好的解法。

@handbook-scenario{数列到底是什么？}

回顾一下，@tech{数列}是按@emph{顺序}排列的若干个数，
因为@emph{有序}，
所以@tech{数列}中的每一@emph{项}都有一个@emph{正整数}@tech{索引}，
用以给该@emph{项}点名。
譬如，@handbook-itemlist[
 #:style 'compact
 @item{从@${1}开始的奇数列：@${
   \underbrace{1}_{\text{第} @:out{1} \text{项}},
   \underbrace{3}_{\text{第} @:out{2} \text{项}},
   \underbrace{5}_{\text{第} @:out{3} \text{项}},
   \underbrace{7}_{\text{第} @:out{4} \text{项}},
   \underbrace{9}_{\text{第} @:out{5} \text{项}},
   \underbrace{11}_{\text{第} @:out{6} \text{项}}
   \cdots
 }}
 @item{本数阵对角线数列：@${
   \underbrace{1}_{\text{第} @:out{1} \text{项}},
   \underbrace{5}_{\text{第} @:out{2} \text{项}},
   \underbrace{13}_{\text{第} @:out{3} \text{项}},
   \underbrace{25}_{\text{第} @:out{4} \text{项}},
   \underbrace{41}_{\text{第} @:out{5} \text{项}},
   \underbrace{61}_{\text{第} @:out{6} \text{项}}
   \cdots
 }}
 @item{著名的斐波那契数列：@${
   \underbrace{1}_{\text{第} @:out{1} \text{项}},
   \underbrace{1}_{\text{第} @:out{2} \text{项}},
   \underbrace{2}_{\text{第} @:out{3} \text{项}},
   \underbrace{3}_{\text{第} @:out{4} \text{项}},
   \underbrace{5}_{\text{第} @:out{5} \text{项}},
   \underbrace{8}_{\text{第} @:out{6} \text{项}}
   \cdots
 }}]严肃地说，
数列中的每一@emph{项}都带有@emph{正整数}@tech{索引}，
不同@tech{索引}对应的数值决定了@tech{数列}的具体内容。
借助数轴，我原创了一种示意图来更直观地表达数列及其顺序：@handbook-sidenote*{
 高年级同学会觉得这个说法眼熟。
 没错，数列的本质就是函数，定义域是@emph{正整数}、值域是@emph{数}的函数。
 @tech{索引}是@emph{自变量}，对应项的数值是函数值。
 }@handbook-itemlist[
 #:style 'compact
 @item{数列的@tech{索引}只用到数轴的正整数部分。}
 @item{数列@${a_n}的生成器绘制成方框，代表直接生成数列各项的运算规则。
  顺着竖直箭头方向，该方框有且仅有一个输入漏斗、一个输出漏斗。}
 @item{从原点往右，每标记一个整数@${n}，
  都顺手把它作为输入喂给@${a_n}，从而输出另一个数，
  即该数列中“第@${n}个数”。}]

@tamer-figure!['seq-axis "数列生成器示意图(以奇数列为例)"]{@odd-seq-line}

对于@fig-ref{seq-axis}的奇数列，它的运算规则是@${a_n = 2n - 1}。
于是，顺着数列生成器的箭头方向，我们可以读出数列任何位置的数。
比如：@${a_1 = @:res{1}, a_5 = @:res{9}, a_{12} = @:res{23}, \cdots}

@handbook-scenario{构造一个索引数阵}

@tech{数列}的规律各不相同，有些一目了然，有些让人毫无头绪。
好在，现在我们知道了，
@tech{索引}是我们理解数列规律的关键，
或者，你可以把@tech{索引}理解成操作@tech{数列}的手柄：
通过指定不同的@tech{索引}，我们就能找到@tech{数列}中对应的数。
而且，@tech{索引}本身构成最简单的@emph{正整数}@tech{数列} @${1,2,3,4,5,\cdots}。

因此，原题中的数阵，我们可以完全不管奇数列的规律，
直接按照空间排列规则，把它的所有@tech{索引}填到数阵中：
@(centered idx-matrix)
如此这般，我们发现第@${11}行第@${2}列填入的@tech{索引}是@${102}，
继而直接计算出该位置原本应该填入的是第@${102}个奇数。
即，@${2 \times 102 - 1 = 203}。
结论与直接填数一致。

那么问题来了，我看不出来@tech{索引}数阵有啥优势怎么办？
那就再细看一下这个数阵的构造过程(@fig-ref{idx-construction})。
该数阵是天然的正方形，按照@tech{索引}填数会恰好填满一个平方数。因此，
第@${k}环的@emph{起始索引}总是@$${(k - 1)^2 + 1}
对于@emph{偶数}环，索引按@emph{顺时针}方向填入；
对于@emph{奇数}环，索引按@emph{逆时针}方向填入。
于是，第@${11}行位于奇数环上，@emph{起始索引}是@${10^2 + 1 = 101}，
填到第@${2}列则@tech{索引}增长为 @${101 + (2 - 1) = 102}，
随后正常计算第@${102}个奇数即可。

@tamer-figure-margin['idx-construction "构造索引数阵"]{
 @(geo-margin-vector (geo-vl-append* #:gapsize 32.0
                                     (for/list ([n (list 3 4 5 6)])
                                       (note-snake-matrix n values mtx-construction-style))))}

怎么样，这个思路确实比较快速了吧？
还能跟前一天的毕达哥拉斯三角形数和正方形数联动。
而它真正的威力，是当原题填入不同的@tech{数列}时，
你只需要知道怎么得到“第几个数”即可。
譬如：假如原题数阵中填入的是从@${6}开始的偶数列，
第@${11}行第@${2}列的答案是多少？

@handbook-scenario{支线任务：让“秒杀”名副其实}

有兴趣自己推导归纳出第@${r}行第@${c}列的@tech{索引}值计算公式吗？

@note-bonus{
 @bold{提示}@~ 环数由行和列的较大值决定。

 对于奇数环：@$$={n =
  (r - 1)^2 + c, & r \geqslant c \\
  (c - 1)^2 + c + (c - r), & r < c\text{。}}}

@handbook-reference[]
