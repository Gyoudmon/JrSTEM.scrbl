#lang scribble/report

@(require "../../literacy.rkt")

@require{../../choices.rkt}
@require{Pythagorean.rkt}

@(require geofun/vector)

@;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
@handbook-root-story{2500多年前的三角形/正方形迷思}


鹅卵石很好看，有时也很有趣。
比如，你可以用它堆出各种各样的几何图形。
在数学这门学科产生的早期阶段，
不少数学家前辈靠着堆鹅卵石发现了很多重要的数学规律，
有些直到现在都是数学和计算机科学的基石。
@article-desc[#:title "鹅卵石里的形数模型"
              #:disciplines (list "语文" "数学" "计算机科学")
              #:concepts (list "序列" "数列求和")
              #:literacy (list "数学抽象" "概念表征" "几何直观")
              #:methods (list "数形结合" "代数运算" "类比" "极限") 2
              #:grades (cons 6 12)
              #:timestamp "2026-10-04"
              #:save-as "Pythagorean@2x.png"
              #:aha-moment (list "几何的点和线是抽象概念"
                                 "真实世界的点和线有尺寸"
                                 "解决尺寸重叠可得求和公式"
                                 "极限可统一离散与连续")]

@note-problem[
 #:figure% 0.1
 #:figure @(geo-vl-append* #:gapsize 20.0
                           @(for/list ([n (in-list (list 1 2 3))])
                              (geo-scale (pythagorean-square n) 2.0)))]{
 古希腊著名的毕达哥拉斯学派把@${1, 3, 6, 10, \dots}这样的数称为三角形数，
 把@${1, 4, 9, 16, \dots}这样的数称为正方形数。
 从图中可以发现，任何大于@${1}的正方形数都可以看作两个相邻的三角形数之和。
 下列等式符合这一规律的是@tamer-choice-blank

 @tamer-choices[#:pad:ex '(2 0.618)]{
  @(para @${13 = 3 + 10})
  @(para @${25 = 9 + 16})
  
  @(para @${36 = 15 + 21})
  @(para @${49 = 18 + 31})}}

本题是典型的@emph{数字规律}题，
题干中的@emph{三角形数}和@emph{正方形数}均以@tech{数列}形式呈现。
换而言之，它们的排列@emph{顺序}很重要，且两个@tech{数列}里的数都按从小到大的顺序排列。
用@emph{瞪眼法}扫一下可以发现，@emph{正方形数}就是平方数，直接计算即可；
@emph{三角形数}乍一看没有特别明显的规律，推荐尝试从相邻数之间找找规律。

@note-solution{
 @bold{答:} C

 @linebreak[]
 按@${1 - 7}的@tech{索引}多写几个平方数：@${ 1, 4, 9, 16, 25, 36, 49, \cdots }。
 可排除 A 选项，因为@${13}介于@${9}和@${16}之间，不是正方形数；@${3}和@${10}虽是三角形数但不相邻。
 启发式多写几个三角形数，@(pythagorean-sequence (list 1 3 6 10 15 21 28 36))，
 可以发现相邻三角形数的间距依次递增@${1}个。
 由此确定只有 C 选项符合图示规律。}

嗯，这题明显有点照顾初学者的意思，太简单了。
但实际上，除了@emph{数字规律}，
本例真正想表达的是@emph{新定义}、@emph{数形结合}，
乃至@emph{数学概念的文本解释}等多种较为本质的数学素养。

@handbook-scenario{序列的文字语言和数学语言}

为方便表达“相邻的@emph{三角形数}”，有必要先给这俩@tech{数列}起个名字：

@handbook-itemlist[
 #:style 'compact
 @item{@handbook-sidenote*{
   顺带一提,任何确定的东西按@emph{顺序}排成一列叫@handbook-deftech{序列}。
   当@tech{序列}里只有@emph{数}时,它就有了个专属名字,叫做@tech{数列}。
 }@emph{定义1}：@bold{三角形数列} @${t_n}指恰好能堆出第@${n}个等腰直角三角形所需的等大鹅卵石数量。}
 @item{@emph{定义2}：@bold{正方形数列} @${s_n}指恰好能堆出第@${n}个正方形所需的等大鹅卵石数量。}]

@centered{
 @(tabular
   (list
    (list
     @tabular[#:pad '(3.0 1.0)
              #:column-properties '((right vcenter left-border right-border) (center left-border right-border))
              #:row-properties '((top-border bottom-border) () (bottom-border) () (bottom-border))
              (let* ([ns (list 1 2 3 4 5 6)]
                     [ppad (geo-rectangle 1 (geo-height (pythagorean-pyramid (length ns) (car hl-colors))) #:stroke #false)]
                     [spad (geo-rectangle 1 (geo-height (pythagorean-highlighted-square (length ns) (car hl-colors))) #:stroke #false)])
                (list (cons @${n}  (map number->string ns))
                      (cons @bold{三角形序列}
                            (for/list ([n (in-list ns)]
                                       [c (in-list hl-colors)])
                              (tamer-cell (geo-ct-superimpose ppad (pythagorean-pyramid n c)))))
                      (cons @${t_n} (map triangle-number ns))
                      (cons @bold{正方形序列}
                            (for/list ([n (in-list ns)]
                                       [c (in-list hl-colors)])
                              (tamer-cell (geo-ct-superimpose spad (pythagorean-highlighted-square n c)))))
                      (cons @${s_n} (for/list ([n (in-list ns)]) (number->string (* n n))))))]
     (elem @($tex:hspace -320)
           (pythagorean-sequence-delta (list 01 03 06 10 15 21)
                                       (list 54 64 80 94 112)
                                       (list 00 24 28 36 42)
                                       hl-colors)))))}

上表清晰地展示了三角形@tech{序列}的构造过程是@emph{不断在前一个三角形的底部追加一行鹅卵石(彩色标记)}，
且@emph{追加的鹅卵石数量总是比上一行多一个}。
这就是为什么@bold{三角形数列} @${t_n}中相邻的两个数之间的间隔会依次递增一个。@handbook-sidenote*{
 注意到了没?
 原本的文字表述很拗口,而且容易理解错了。
 用字母给@emph{三角形数列}起名之后是不是简洁、清晰很多了?
 所谓@emph{定义}，其本质就是“起个名字”。
 }数与图形在这一刻得到了统一。
更具体地说，通过观察表格前两行里的数值和图形，
我们可以更精确地描述@bold{三角形数列}的递增关系，
第@${n}个三角形数比它前一个(第@${n - 1}个)三角形数多一条含@${n}颗鹅卵石的底边。即：
@$${t_n = t_{n - 1} + n, n \geq 2}

将@tech{序列}中的每个鹅卵石三角形逆时针旋转@${45}°就能得到看着更顺眼的半个鹅卵石正方形，
且鹅卵石三角形的底边就是正方形的对角线(也标记为相同颜色)。
@emph{按照古典几何常识,一个正方形可以沿着其对角线分成两个相同的等腰直角三角形}。
但@emph{当用两个相同的鹅卵石三角形拼接成一个鹅卵石正方形时，两个鹅卵石三角形会共用一条底边}，
其中一个去掉底边之后就变成了@emph{三角形序列}中它前面的那个三角形(@fig-ref{2t->s})。
于是，我们可以用数学语言表达图示规律@:res{任何大于1的正方形数都可以看作两个相邻的三角形数之和}：
@$${ s_n = t_{n - 1} + t_n, n \geq 2 }

@tamer-figure-margin['2t->s "用鹅卵石三角形拼接正方形"]{
 @(let* ([arrow (geo-arrow 16.0 45.0 pi/2)]
         [color (rgb* 'ForestGreen)]
         [lhs (pythagorean-half-square 5 color <)]
         [rhs (pythagorean-half-square 5 color >)])
    @(geo-vc-append #:gapsize 20.0
                    @(geo-blank 1 40) ; 40 for one lineheight
                    @(pythagorean-pyramid 5 color)
                    arrow
                    lhs
                    arrow
                    @(geo-lc-superimpose lhs (geo-inset rhs 0.0 6.0))
                    arrow
                    @(geo-lc-superimpose lhs rhs)))}

@handbook-scenario{支线任务：利用规律对数列求和}

回过头来再看一眼@emph{三角形数}，它本身也隐藏着另一个@tech{数列}，
那个我们所有人都再熟悉不过的@emph{正整数}@tech{数列}。
从上往下看鹅卵石三角形，每一行所含鹅卵石的数量就是最自然的数数：
@${1, 2, 3, 4 \cdots}
而第@${n}个@emph{三角形数}的值其实就是@${1 + 2 + \cdots + n}。
换句话说，本例提供了另一种计算@emph{前@${n}个正整数之和}的思路，
与我们在小学阶段推导三角形面积计算公式的思路同源，
但是别忘了补回拼接时被合并的底边：
@$${t_n = \frac{1}{2}(s_n + n) = \frac{1}{2}(n^2 + n) = \frac{n(n + 1)}{2}}
结论与倒序相加法一致。

@note-bonus{连续正整数@tech{数列}中，相邻两个数的差固定是@racket[1]。
 想挑战一下自己的同学也可以进一步思考，
 如果相邻两个数的差是大于@racket[1]的固定整数(即公差是整数的任意等差@tech{数列})，
 是否也能通过堆鹅卵石归纳出它前@${n}个数的和？
 提示：可回忆小学阶段如何推导三角形和平行四边形面积的。}

@note-critical[
 @list{本例涉及两个结论：
  @handbook-itemlist[
 #:style 'ordered
 
 @item{正方形的面积等于沿其对角线切开的两个全等三角形面积之和}
 @item{正方形数是两个相邻的三角形数之和}
 ]
  它们矛盾吗？}

 @list{
  在回答问题之前，先看一个小魔术。不断用更小的鹅卵石@emph{密集}堆砌正方形：
  @centered{@(let ([color (rgb* 'DarkOrange)])
               (geo-hc-append #:gapsize 24.0
                              @(pythagorean-compact-square  5 8 color)
                              @(pythagorean-compact-square 10 4 color)
                              @(pythagorean-compact-square 20 2 color)
                              @(pythagorean-compact-square 40 1 color)
                              @(pythagorean-compact-square 80 1/2 color)
                              @(geo-text "……")
                              (let* ([ssize (* 5 8 2)]
                                     [dsize (- ssize 0.0)])
                                @(geo-cc-superimpose (geo-square ssize #:stroke (desc-stroke #:color black #:join 'round) #:fill black)
                                                     (geo-anti-diagonal #:stroke (desc-stroke #:width 0.5 #:color color #:cap 'round)
                                                                        dsize dsize)))))}
  当鹅卵石小到几乎没有尺寸时，它们堆砌出的正方形就很逼近几何学中真正的正方形了。
  此时正方形的边长就从原先的@focus{能够一个一个数出来的整数}变成了@focus{没法数、必须借助工具测量的连续线段}。
  
  @emph{在古典几何学中，点被定义成没有大小的基本图形，由点构成的线段没有宽度、面积为@racket[0]。}
  因此，对于标准几何学上的正方形，沿其对角线分出的两个全等三角形，
  其面积之和仍然正好等于原正方形的面积，
  对角线面积为@racket[0]，
  重叠与否不会影响计算结果。

  @hspace[4]当点的大小不能被忽略时，我们就必须认真考虑线段的宽度。
  而且，这种情况并非你以为的那么罕见。
  真实世界的点都是有大小的：
  @handbook-itemlist[
 #:style 'compact

 @;item{古早时期的数学家用鹅卵石研究几何图形，鹅卵石是有大小的点，鹅卵石的数量可以用来近似表示面积。}
 @item{计算机图形学工程师研究屏幕成像如何更细腻，像素是有大小的点，屏幕上的像素数量可以用来近似表达面积，术语也叫做“分辨率”。}
 @item{用乐高堆手办，或在 Minecraft 里建造逼真场景，都是通过换用更小的积木颗粒。
    颗粒越小成品越细腻，颗粒的数量可以用来近似表示实际体积。}]

  所以，上面两个结论并不矛盾，只是有明显的适用场景。
  观察上述图形魔术的变化规律，在鹅卵石越堆越密的过程中，
  虽然对角线包含的鹅卵石数量越来越多，
  但在整个鹅卵石正方形中的占比却是越来越小。
  你可以大胆想象，对角线迟早会“细”到可以忽略不计，
  那时，这两个结论就莫名其妙地统一了。
  
  类似的情形也发生在推导圆的面积时，
  记起来小学时圆被“展开”成长方形的过程了没？}]

@handbook-reference[]
