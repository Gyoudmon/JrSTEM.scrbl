#lang scribble/report

@require{../zh.rkt}
@require{terminalia-molinetii/tree.rkt}
@require{terminalia-molinetii/repl.rkt}
@require{terminalia-molinetii/plant.rkt}

@(require geofun/vector)

@;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
@handbook-root-story{伪·二叉树是棵什么树？从二叉树到叶脉网络}

@article-desc[#:keywords ["植物学" "顶端优势" "递归" "分形" "L-system"]
              #:timestamp "2026-06-22"]

@(let ([tm-scale 0.265])
   @tamer-figure!['two-bin-trees @list{图中有两棵树，一棵是@tech{二叉树}，另一棵也是@tech[#:key "pseudodichotomous"]{@:val{二叉树}}}]{
 @(para (geo-scale the-binary-tree (/ (* 1000 tm-scale) (geo-height the-binary-tree))))
 @(para (stone-image "biology/terminalia-molinetii/terminalia-molinetii.png" #:scale tm-scale))})

@handbook-scenario{二叉树}

无论是在物理世界还是在数字世界，树都是非常常见的东西。
一眼看过去，树的典型特征是：从一个主干开始，每隔一段距离就会产生一个分叉，
且分叉出去后都不会再汇合。
@fig-ref{two-bin-trees}的两棵树的每个分叉点都只产生最多两条分支，
数学家和计算机科学家称这样的树为@tamer-deftech[#:origin "Binary Tree"]{二叉树}。

人们使用树形结构的历史由来已久，
不过相对于把树当作一种分类工具(@fig-ref{angiosperm}，@fig-ref*[#:subidx 'a]{Dbranching}，和 @fig-ref{megaphyll})，
计算机科学围绕树形结构设计和发展出了若干高效的结构模型用以组织和操作数据，
进而解决各种各样的复杂问题。
比如，教会计算机做算术题(@fig-ref{two-bin-trees})。

@handbook-scenario{不自然的大自然}

现在，请将注意力放到右边的@tech[#:key "pseudodichotomous"]{@:val{二叉树}}上。
你是否隐隐约约感觉哪里怪怪的？那张图片有可能是假的吗？
截止到2026年5月，在没有任何上下文的情况下，
Gemini 和 ChatGPT 都会说“这是真实树木的概率不高”，
因为树枝的晶格规律感太强了，
像极了借鉴蜂巢结构的艺术表达。

那张图片确实是如假包换的照片，
最可能是尖刺榄仁，
主要分布于加勒比海附近的海岛上。
大家更习惯叫它“尖刺黑橄榄”或“矮黑橄榄”，
只不过，叫橄榄的植物挺多的，而亲缘关系并不近。

@tamer-figure!['angiosperm "被子植物支序简图"]{@(stone-image "biology/terminalia-molinetii/angiosperm.png" #:scale 0.5)}

@fig-ref{angiosperm}中给尖刺榄仁的配图最早出现在互联网的时间是 2008 年，
这就进一步佐证了自然界确实存在不自然的东西。
除了尖刺榄仁，还有很多其他植物可以长出典型的几何特征。
比如， Sophora @${prostrata} 和 Korokio，
它俩都是新西兰土生土长的灌木，且远谈不上是近亲。
特别是 Korokio，它看上去比 Sophora @${prostrata} 更有攻击性，
因此人称“铁丝网灌木”。

@handbook-scenario{植物形态之美}

很多人抱怨植物学缺乏像动物学那样统一的底层原理。
某种程度上这确实是事实，
但我更倾向于认为是生物教科书对植物学知识的编排逻辑有问题：
它们总是火急火燎地让学生背诵一大堆不知所云的概念。
然而丢下课本、走近自然，
我们却遗憾地发现眼前的植物跟教科书插图经常毫无关联，
甚至不知道该如何观察一株植物。

今天换个视角，先看两幅植物素描像：

@(let ([s 0.62])
   @tamer-figure!['sketch "植物形态素描"]{
 @(para (geo-scale the-woody-plant s) (geo-desc the-woody-plant))
 @(para (geo-scale the-herbaceous-plant s) (geo-desc the-herbaceous-plant))})

有点抽象，但能一眼看出来它们确实是植物的素描。
左边那个像对抗狂风的树，你甚至能想像出树叶随风飞走的景象，再配个伤感的动漫音乐，氛围感拉满；
右边那个可以联想到很多植物的穗，它们可能具有漂亮的羽毛状叶片和柔软的茎，随着微风摇曳。

你觉得画出那样一幅素描需要练习多久？一周、一天？十分钟足矣！

@handbook-action{单轴分枝：莽到极致的向阳而生}

@(let ([ms 0.48])
   @tamer-figure!['Mbranching (format "高等植物分枝模式: ~a" (geo-desc the-monopodial-branching)) #:sub-align 'center]{
 @(para (geo-scale the-monopodial-branching ms) "理论模型示意图")
 @(para (geo-scale the-standard-tree/30 ms) (geo-desc the-standard-tree/30))})

@fig-ref*[#:subidx 'a]{Mbranching}描述的是教科书里典型的树的本能行为：
为了获得更多阳光，植物的顶芽会卯着劲往上长，甚至不惜抑制自己的侧芽。
没错，这就是植物学界鼎鼎大名的@tamer-deftech[#:origin "Apical Dominance"]{顶端优势}。

图中字母代表@emph{芽}的生长点，位于@emph{茎节}处，
字母顺序大致反映了发育顺序，但时间上可能会有重叠。
比如，@${B}肯定比@${C}先发育， 但@${B_2}和@${C_1}则可能同时长出。
具体来说，植物发芽破土而出，从@${A}点开始，
沿着 @${ B \rightarrow \cdots \rightarrow E \rightarrow \cdots} 的路径长高。
顶芽离侧芽越近，抑制效果越强。
因此，侧芽@${B}会最先摆脱抑制发展自己的侧枝，
然后是@${C}、@${D}、@${E \cdots\cdots}
有趣的是，所有侧芽也都会带着自己的@tech{顶端优势}向前生长。
如此这般，年复一年，我们就会看到一棵标准的塔状树，
以及由它们构成的小树林、森林。

@(let ([ts 0.36])
   @tamer-figure!['ex:Mbranching "单轴分枝植物"]{
 @(para (stone-image "biology/terminalia-molinetii/forest-by-JuliusSilver.png" #:scale ts) "花旗松针叶林")
 @(para (stone-image "biology/terminalia-molinetii/forest-by-NinaLogzej.png" #:scale ts) "云杉森林")
 @(para (stone-image "biology/terminalia-molinetii/coconut-tree.png" #:scale ts) "龟屋椰子树")})

代表物种有裸子植物松柏目成员(@fig-ref*[#:subidx 'a]{ex:Mbranching}和@fig-ref*[#:subidx 'b]{ex:Mbranching})。
此外，被子植物椰子树是个极端案例，它放弃了所有侧枝全部用来长高，但顶端仍有侧芽发育成的繁殖器官；
同时，弯曲的椰子树主干(@fig-ref*[#:subidx 'c]{ex:Mbranching})也表明了@focus{树枝分叉看的是有没有长出新芽，
 而非枝干有无弯曲拐点}。

好的。现在，我猜你心里有一个模糊的想法，
如果不考虑植物的生理和环境约束，
顶芽和侧芽的生长过程都在重复同一件事：@handbook-itemlist[
 #:style 'ordered
 @item{@emph{所有芽}往前长一段，留下个新芽，新芽转个方向 [拍照/手绘记录]}
 @item{@emph{所有芽}往前长一段，留下个新芽，新芽转个方向 [拍照/手绘记录]}
 @item{@emph{所有芽}往前长一段，留下个新芽，新芽转个方向 [拍照/手绘记录]}
 @item{……}
 ]巧了，植物学家也是这么想的。1968年，
有个叫 Lindenmayer 的人干脆利落地把植物生长过程提炼成了三个操作：
@emph{前进}、@emph{左转}、@emph{右转}，
分别用符号@${F}、@${+}、@${-}表示。
组合这三个操作就能配置出不同的生长规则，从而生成不同外观的植物。
按照这个思路设计的探索植物生长规律的系统叫做 @handbook-deftech{L-system}。
于是，我们可以用如下的方式定义两条规则(@:sym{TR} 和 @:sym{FF})：

@racketblock[(define-renamon-rule! TR #:= FF [=> + TR] [=> - TR] FF TR #:- F)
             (define-renamon-rule! FF #:= FF FF #:- F)]

按照你上面那个模糊的印象，
规则是可以重复、但不应该一直重复的过程。
为方便表述，我们把“重复的轮数”称作@handbook-deftech[#:origin "Order"]{阶}。
假如一轮都不重复，即种子刚刚发芽破土而出，
体现为执行 @:pn{#:-} 后面的动作，
通常就是“前进一步(@${F})”(@fig-ref*[#:subidx 'a]{TR})；
每一轮重复要干的活声明在 @:pn{#:=} 和 @:pn{#:-} 之间，
但在什么时机重复由你设计规则时自行决定。
此外，分枝点和新芽的@focus{独立}操作放在带箭头的中括号里(@racket[[=> ]])。
于是，本例中执行规则 @:sym{TR} 时，在剩余轮数归零前，
都会有序执行以下操作：@handbook-itemlist[
 #:style 'ordered
 @item{顶芽执行规则 @:sym{FF} 向前移动}
 @item{@racket[[=> + TR]] 产生新芽@handbook-itemlist[#:style 'ordered
                     @item{新芽执行规则 @:sym{+} 左转}
                     @item{作为自己分枝的顶芽重复规则 @:sym{TR}}]}
 @item{@racket[[=> - TR]] 产生新芽@handbook-itemlist[#:style 'ordered
                     @item{新芽执行规则 @:sym{-} 右转}
                     @item{作为自己分枝的顶芽重复规则 @:sym{TR}}]}
 @item{顶芽继续执行规则 @:sym{FF} 向前移动}
 @item{重复规则 @:sym{TR}}]
请先自己对照规则和@fig-ref{TR}细细体会一棵标准的树是如何长出来的。

@(let ([step 8])
   @tamer-figure!['TR @list{@:sym{TR}规则快照：所有芽向前移动，各产生两个新芽，新芽有规律地转向}]{
 @(para (colorful-tree*! (new-renamon step) #:angle pi/6 #:order 0) "种子发芽了")
 @(para (colorful-tree*! (new-renamon step) #:angle pi/6 #:order 1) "标准树雏形(一阶树)")
 
 @(para (colorful-tree*! (new-renamon step) #:angle pi/6 #:order 2) "开枝散叶(二阶树)")
 @(para (colorful-tree*! (new-renamon step) #:angle pi/6 #:order 3) "勃勃生机(三阶树)")
 @(para (colorful-tree*! (new-renamon step) #:angle pi/6 #:order 4) "枝繁叶茂(四阶树)")})

来，一起找找规律看。
@fig-ref*[#:subidx 'b]{TR}是完整执行过一轮 @:sym{TR} 规则后的标准树雏形(一阶树)，
能直观反映我们的规则符合预期。
剩下的交给它自己就行：把自己克隆三份分别嫁接到顶芽和两个侧芽所在的位置，
我们就得到了@fig-ref*[#:subidx 'c]{TR}的二阶树。
由于每一轮重复，顶芽都比侧芽多执行一次 @:sym{FF}，
所以嫁接到顶芽的克隆体是直接@emph{长}出来的(@:sym{FF}@~ @:sym{TR}，先生长再嫁接自己)，
嫁接到侧芽的克隆体则是@emph{替换}了整个侧枝(@:pn{+/- }@:sym{TR}, 转向之后未生长、直接嫁接自己)。
同理，请重新体会从@fig-ref*[#:subidx 'c]{TR}到@fig-ref*[#:subidx 'd]{TR}、
从@fig-ref*[#:subidx 'd]{TR}到@fig-ref*[#:subidx 'e]{TR}的过程。
以此类推，到第七轮时，我们就能得到@fig-ref*[#:subidx 'b]{Mbranching}。

注意对照@fig-ref*[#:subidx 'a]{TR.act}的活动图，
@tech{阶}在第一次执行 @:sym{FF} 前就递减了，
这就是为什么这棵标准树可以通过克隆和嫁接比它低一阶的树来刻画。

@tamer-figure!['TR.act @list{扁平化的 @:sym{TR} 规则@~}]{
 @(para @(geo-scale @tr.act 0.45) "活动图")
 @(para @(geo-scale @the-call-tree 0.6) @list{三阶 @:sym{FF} 的@tech{二叉树}展开})}

另一个产生以假乱真@tech{顶端优势}的秘诀是规则 @:sym{FF}，
它每一轮重复都会两次执行自己。
于是，顶芽初次分枝的步进长度会按2的幂增长。
这里其实隐藏着@tech{二叉树}的一个经典应用：
你可以自顶向下、高屋建瓴地画出 @:sym{FF} 的执行过程。
对照@fig-ref*[#:subidx 'b]{TR.act}，
三阶 @:sym{FF} 的实际步进次数就是 @:sym{FF@subscript{3}} 的数量。
注意，@:sym{FF} 作为 @:sym{TR} 的一个步骤，
它的@tech{阶}也是按递减之后的值计算的。

嗯，像这样“重复自己”的动作，初级说法叫套娃，
高级说法叫@handbook-deftech[#:origin "Recursion"]{递归}。
如果这个动作碰巧画出了自相似的图形，
那产生的图形叫@handbook-deftech[#:origin "Fractal"]{分形}。

由此，我们可以初步得出一个结论，
@:res{从几何角度讲，理想的植物形态是各种各样的@tech{分形}}。

@handbook-action{合轴分枝：拒绝内卷方能各显神通}

@(let ([ms 0.60]
       [ts 0.36])
   @tamer-figure!['Sbranching (format "高等植物分枝模式: ~a" (geo-desc the-sympodial-branching))]{
 @(para @(geo-scale the-sympodial-branching ms) @list{理论模型示意图(含多种特例)})
 @(para @list{})
 @(para (stone-image "biology/terminalia-molinetii/the-pedunculate-oak.png" #:scale ts) "英国栎")
 @(para (stone-image "biology/terminalia-molinetii/forget-not-me-flower.png" #:scale ts) "勿忘草")})

@fig-ref*[#:subidx 'a]{Sbranching}描述的是教科书外，
我们在现实生活中最常看到的树木形态：
如果顶芽出于某种目的战术性放弃生长，
被它抑制的一条或多条侧枝就会带着它的那一份接力生长。

图中红色圆点代表顶芽退役，原因多种多样，
可以是基因或激素调控下的自然凋零、适龄成花/卷须、木质化、休眠等；
也可以是受外力干扰而中道崩殂。
通常侧枝各显神通毫无章法(如@${B}、@${C}、@${M}、@${N}点)，
但在极其偶然的情况下，
它们也确实可能产生不少令人叹为观止的几何形态。
比如：@handbook-itemlist[
 #:style 'compact

 @item{铁丝网灌木对应图中@${S}点处展开的@handbook-deftech[#:origin "divaricate"]{发散型}分枝：
  顶端停止生长，侧枝以较短的节间距、较明显的角度交替接力，
  形成独特的之字形枝条，整株植物看上去像一张网。
  新西兰灌木特别偏爱此类枝型，
  能在多个不同的演化支里发现独立演化的物种。}

 @item{尖刺榄仁对应图中@${P}点处展开的@handbook-deftech[#:origin "pseudodichotomous"]{@emph{@focus{伪}二叉分枝}}：
  顶芽停止生长，留下一簇树叶，两条侧枝则以固定夹角各自推进，
  形成极其稀有的蜂窝状枝条。
  注意，你能看出来，@:res{
   它的两条侧枝有主次之分，其中一条占据主导地位成为新的主干}，
  这也是称它“伪”的原因。
  有趣的是，它碰巧也呈现出之字形。}

 @item{图中@${H}点处展开的是@handbook-deftech[#:origin "helicoid"]{单侧螺旋状}分枝：
  顶端停止生长，但总是同侧侧芽接力。
  树枝的单侧螺旋不常见，如果有，多半会旋在水平面上(@fig-ref*[#:subidx 'b]{Sbranching});
  花花草草那个小身板配合一下重力会形成一簇簇漂亮的螺旋状聚伞花序(@fig-ref*[#:subidx 'c]{Sbranching})。
  事实上，花序轴就是摆脱了营养枝原始使命、转为繁殖功能的变态枝条，
  @focus{本文对枝条分枝模式的所有讨论也都适用于花序}。
  而且，花序的分枝模式比枝条丰富很多，更精细也更复杂。}]

虽然合轴分枝起源古早，
但它真正作为优势演化策略的时机还得是被子植物的兴起，
因为开花结果能自然终止@tech{顶端优势}。
同时，由于侧枝壮大，树的整体形态从塔状变为伞状，
可以充分利用横向空间增加光合作用面积：
每一片叶子都能领到一份光、
每一个枝头都繁花盛开、蝶飞蜂舞。

不知你注意到没，合轴分枝植物还有一个明显特征，
它们的枝干似乎不太喜欢直挺挺地往前长，就是要变着法子转弯。
这也是植物的趋光性和避阴本能使然，既然主干不再笔直长高，
那上层的枝干和树叶势必就会挡着下层的枝干，
下层的顶芽受到不均匀光照，
就会向着光照更充足的方向转弯。
这事神奇就神奇在，
上层的枝条甚至会主动转弯给下层枝条让路。
又，@focus{树枝分叉看的是有没有长出新芽，
 而非枝干有无弯曲拐点}。

于是，@tech{分形}还是那个@tech{分形}，
当在生成规则里引入生命活动规律和环境因素时，
我们就能得到更逼真的计算机生成模型：

@(define (the-stochastic-tree order angle desc)
   (define tree (the-tree*! #:order order (make-renamon 50 #:stroke track-pen #:angle (~rad angle 'deg) #:desc desc)))
   @(para @(geo-scale tree 0.5) (geo-desc tree)))

@tamer-figure!['ST @list{引入了随机性的@tech{分形}规则}]{
 @(the-stochastic-tree 10 22.5 "常规树")
 @(the-stochastic-tree 10 36.0 "常规树")
 @(the-stochastic-tree  6 60.0 "神似尖刺榄仁")}

@fig-ref{ST}表明，@tech{阶}(@${n})决定了树的复杂程度；
侧芽偏转角(@${\delta})决定了植物像不像棵树。
我的意思是，按照现有模型，它生成的树是否会有违和感。
假如要生成花花草草，生长规律差不多，但参数会完全不同，
成图给人的感觉也会完全不同。
前文你已经见过这样的素描像了(@fig-ref{sketch})。

基于生活中能直接观察到的常识，本模型有以下特别考究：@handbook-itemlist[
 #:style 'compact
 
 @item{随机数是设计重点，不随机或完全随机都可能会导致产生的图不像棵树。
  因此，侧芽偏转角(@${\delta})是一个参考值。
  主干和较粗的枝条的实际偏转角比率介于 @:val{0.50} 和 @:val{0.85}；
  细枝条的偏转比率则介于 @:val{0.75} 和 @:val{1.15}。}

 @item{木本植物区别于其他植物的代表特征是，
  它们@focus{除了向上生长外，茎还会增粗}，所以有年轮。
  且，@focus{所有分枝截面积之和约等于母枝截面积}。
  因此，本模型中的枝条粗细衰减比率是 @:res{@${\frac{1}{\sqrt{2}}}}；}

 @item{受重力和其他物理因素的限制，树越高越难长高。
  因此，枝条的@emph{节间距}衰减比率是 @:val{0.8} 或 @:val{0.7}。
  取决于下一段枝条是主侧枝还是次侧枝。}]

@handbook-action{演化优势？}

那么就有人要问了，植物长成几何外形有啥演化优势吗？
按照一般思路，你也许会期待我从生态系统角度严肃解答。
但这次我想说：@emph{你管不着}。

演化生物学科普的一贯叙事口吻是：
刚开始的时候，大家百花齐放、百家争鸣，
然后其他尝试都死了，
活下来的这个自然就成了全村的希望。
问题是，这个思路过于强调了生命的主动性、
也过于简化了自然的复杂性。
相对于人类历史，生物演化史从来就不是王侯将相的家务事。

生命很坚韧，再弱小的生命也有机会找到它们自己的破局之道。
来看几个经典案例：

@(let ([3s 0.35]
       [2s 0.54])
   @tamer-figure!['diversity:inflexible "植物多样性"]{
 @(para (stone-image "biology/terminalia-molinetii/Hawaii-Running-Tree.png" #:scale 3s) "夏威夷跑树")
 @(para (stone-image "biology/terminalia-molinetii/Changsha-Tower-Celtis.png" #:scale 3s)  "长沙惜字塔朴树")
 @(para (stone-image "biology/terminalia-molinetii/Shandong-13-Forked-Pinus.png" #:scale 3s)  "山东十三杈子树")
 @(para (stone-image "biology/terminalia-molinetii/Hangzhou-Heart-Tree.png" #:scale 3s) "杭州心脏树")

 @(para (stone-image "biology/terminalia-molinetii/Crown-Shyness.png" #:scale 2s) "树冠羞避")
 @(para (stone-image "biology/terminalia-molinetii/Strangler.png" #:scale 2s) "半附生绞杀")})

@handbook-itemlist[
 #:style 'compact
 
 @item{夏威夷跑树姿态妖娆，看着像追风少年，实际确实就是被持续强烈的海风吹的。}
 
 @item{长沙惜字塔朴树是树塔共生奇观，树根顺着塔身扎到地面，但其实也算是植物的常规操作。
  假如，人类突然消失，人类城镇这种人造栖息地里想必会刷出无数同类奇观。}

 @item{山东十三杈子树的本体是黑松树，
  也是典型的单轴分枝植物，且@focus{侧枝轮生}。
  因此，它是个可遇不可求的活样本。
  不知出于何种原因，其主干被毁，
  断裂处一圈轮生的侧枝解除抑制，同时获得了生长动力。
  可见，单轴分枝和合轴分枝植物的生长模型并无太大差别，
  只不过单轴植物失去顶芽的因素多半来自外力干扰。而且，
  可能是因为单轴植物对侧枝的基因调控能力不如合轴分枝植物丰富，
  它的侧枝并不是真的主干，全都按照基因设定的程序直挺挺地往前长，
  遇到石头才被动转弯。}

 @item{杭州心脏树的本体是香樟树，
  这是个合轴分枝植物遭外力干扰而断肢求生的故事。
  夏天持续高温使其所有侧枝的顶芽和叶片都扛不住而枯萎，
  但是靠近主干的侧芽依旧可以靠着根部传过来的营养物质继续存活。
  仔细看你甚至能发现，新芽和新叶在努力汇聚而非发散，
  因而显得更靠近树根。}
 
 @item{树冠羞避现象是单一树种的礼让行为。
  同一种植物的高度、生活习性相同，
  当它们挤在一起时就特别容易产生摩擦。
  于是，它们就演化出了一种协作机制：
  在各自的树冠画一道线，尽量不越界，大家都开心。
  这事已经很神奇了，但更神奇的是，
  有风吹过时，树冠随风摇动竟然也不会越界。
  这时站在树下仰望，你能看到很奇妙的律动。}
 
 @item{半附生绞杀则是复杂雨林里的竞争行为。
  雨林是典型的立体生态，各种高度的树都立在自己的生态位里。
  像榕树这种，实力很强但就是长得慢的植物经常占不到优质阳光，
  那就跟动物合作，让种子扎根在先长高的树上，
  然后生根缠绕住宿主直接将其杀死。
  听着很残忍，其实是清道夫行为。
  健康的宿主没那么容易被干掉，
  被绞杀的往往都是老弱病残，
  整个生态保留的还是优质基因。}]

所以说，植物的形态，
首先是因为它们的生理特点和物理结构@emph{能}长成这样，然后才是环境的筛选。
温和环境更包容，严苛环境则会逼出神通。
何况，环境本身也在变，优势劣势随时可能互换。
某个具体现象的成因，很可能都是事后瞎解释，
因为，当年的环境因素已经无从考证。
总之，我们现在看到的植物形态都只是漫长生命史的一个切片，
不见得是最好的，更不见得就非此不可。
只要没有违背物理规则，
保留这些或随意、或精妙、或平平无奇的多样性才是整个生态可持续的前提。

回过头来再看一遍@fig-ref{sketch}的植物素描，
它们带着对环境的反应，
生成规则却并没有超出 @tech{L-system} 的基本操作，
分别是：
@racketblock[(define-renamon-rule! W #:= W W - [=> - W + W + W] + [=> + W - W - W] #:- F)
             (define-renamon-rule! H #:= FF + [=> [=> - H] H] - FF [=> - FF H] + H #:- F)]

@tamer-figure!['more-example @list{@fig-ref*[#:subidx 'a]{sketch} 和 @fig-ref*[#:subidx 'b]{sketch}生成规则，从一阶到三阶}]{
 @(para (geo-hb-append (woody-plant*! (new-plain-renamon 6.0 1) #:order 1)
                       (herbaceous-plant*! (new-plain-renamon 8.0 2) #:order 1)))
 @(para (geo-hb-append (woody-plant*! (new-plain-renamon 6.0 1) #:order 2)
                       (herbaceous-plant*! (new-plain-renamon 8.0 2) #:order 2)))
 @(para (geo-hb-append (woody-plant*! (new-plain-renamon 6.0 1) #:order 3)
                       (herbaceous-plant*! (new-plain-renamon 8.0 2) #:order 3)))
 @(para @list{})}

@handbook-scenario{二歧分枝：一生二、二生四、四生叶脉网络}

到目前为止本文出现的所有神似@tech[#:key "pseudodichotomous"]{@:val{二叉树}}的分枝都是@tech{伪二叉分枝}，
但这个名字显然表明了存在真正的二叉分枝，
生物学家更喜欢叫它二歧分枝。
只不过，在现存高等植物中，二歧分枝极其罕见，
我们得先回到4.5亿年前的地球，
奥陶纪晚期，第一批苔藓植物成功登陆。
植物长高的欲望是写在基因里的，
奈何苔藓们在潮湿地表挣扎了将近2500万年却始终困守一隅。
直到志留纪中期，第一批携带维管束的植物成功登陆，
终于能够触碰距离地面数十厘米高的天空了，
相当地了不起。然后，它们就灭绝啦。
原因恰恰就在于纯粹的二歧分枝完全打不了一点。

@(let ([ts 0.54])
   @tamer-figure!['Dbranching (format "高等植物分枝模式: ~a" (geo-desc the-dichotomous-branching))]{
 @(para (geo-scale the-dichotomous-branching 0.60) "早期维管植物示意图")
 @(para (geo-scale the-dichotomous-clade-tree 0.42) "二歧分枝植物支序简图")
 
 @(para (stone-image "biology/terminalia-molinetii/lycopodium.png" #:scale ts)  "石松(均等分枝)")
 @(para (stone-image "biology/terminalia-molinetii/selaginella.png" #:scale ts) "卷柏(不等分枝)")})

@fig-ref*[#:subidx 'a]{Dbranching}即是最早登陆的那批维管植物的标准模型。
彼时，植物还没有根茎叶分化。
那条光溜溜的身子，你可以叫它@emph{茎}，
也可以像生物学家那样叫它@emph{轴}。
@emph{横轴}(@emph{匍匐茎})贴着土壤或淤泥生长，将来会演化成真正的@emph{根}，
但眼下只能靠(图中标记为土黄色的)@emph{假根}固着，顺便吸收水和养分；
@emph{竖轴}(@emph{气生茎})向上生长，尽可能长到最高，
然后在顶端分化成(图中标记为黄色的)孢子囊繁殖下一代。

由于@emph{轴}尚未演化成真正的@emph{茎}，
大体相当于一根实心的有机导管(@emph{原生中柱})，
没有@emph{髓部}和@emph{维管束环}增不了粗；
没有@emph{茎节}和@emph{腋芽}抗不了外力干扰。
顶端@emph{分生组织}只会死板地把自己活生生劈成两个一模一样但更细的轴继续生长。
问题是，这种绝对平均的分裂方式听着就像个没被自然毒打过的新兵蛋子，
更遑论运输效率会逐级锐减，越高就越难长高。
即使运气不错熬到了能繁殖的年纪，
顶端的孢子囊越堆越多也容易头重脚轻。
于是，初代维管植物的长高夙愿终究还是被自己的身体面板给锁死了。

@fig-ref*[#:subidx 'b]{Dbranching}简单罗列了二歧分枝维管植物的部分代表物种。
它们虽然几近全灭，
但生命嘛，总会有少数幸运儿能找到破局之道。
一支是工蕨后代石松类，
它们的茎分化出了@tech{小型叶}，
带着祖先的二歧形态一直存活至今(@fig-ref*[#:subidx '(c . d)]{Dbranching})；
另一支是三枝蕨类，
其存在本身即是@tech{大型叶}成型过程的证据。
此后，命运的齿轮开始瞎转，
真蕨类植物、裸子植物、甚至被子植物分别发力，
最终共同塑造了如今纷繁复杂的地球生态。

此外，无维管的苔藓植物和水生植物中也有很多二歧分枝物种，但不在这展开了。

@handbook-action{突起学说：小型叶的演化}

因为化石证据不完整，@tech{小型叶}的起源理论较多，
生命科学教科书比较倾向于@handbook-deftech[#:origin "Enation Theory"]{突起学说}:
光溜溜的@emph{轴}上长出了无维管的麟状或刺状突起物，
后来主干维管束分叉伸入其中就变成了@handbook-deftech[#:origin "Microphyll"]{小型叶}。
@tech{小型叶}结构原始，
无叶柄，主叶脉不分叉(@fig-ref*[#:subidx 'd]{Dbranching})。
一般表面积较小(但可以很细长)，
配给坚持二歧分枝的初级高等植物倒也够用。
你运气好的话，或许能在其他植物脚下不起眼的地方找到它们。

@handbook-action{顶枝学说：大型叶的演化}

我们日常所说的@emph{叶}(Leaf)特指@tech{大型叶}，
因为目之所及，除苔藓、石松以外的所有高等植物都是@emph{真叶植物}。
即便部分真叶植物被环境毒打后会简化、并长出@tech{小型叶}的样子，
它们的本质仍然是@tech{大型叶}。

既然在复杂的自然界里维持绝对平均的二歧分枝条件苛刻，
那索性就不要平均发育。
于是，长势较好的那一支就逐渐变成了主轴；
颓废的那一支则干脆把自己拍扁躺平；
慢慢地，处在同一平面的邻近细小枝条之间竟然长出了鸭蹼状的叶肉。
@handbook-deftech[#:origin "Megaphyll"]{大型叶}自此成型，
整个过程可概括为@fig-ref{leaf-evo}。
而且，这个过程有着更可靠的化石证据和发育证据支持。

@tamer-figure!['leaf-evo "叶的演化"]{@(stone-image "biology/terminalia-molinetii/leaf-evolution.png" #:scale 0.64)}

本文开头提到，树(和树形结构)的典型特征是“一旦分叉就不再合并”。
那是因为树生长在立体空间里，没被外力束缚，
枝条与枝条之间总能错开生长。
但是平面化之后的侧枝被封在了叶片里，它们如果继续生长、分叉，
就一定会有机会交叉、联通，形成网状叶脉。
而且，这个结果也是植物喜闻乐见的，
原因依旧还是二歧分枝的硬伤。比如，
某条叶脉被虫子咬断，
那它分叉出去的所有下级叶脉就都白长了。
网状叶脉四通八达，一条断了，其他通路不受影响。
于是，二歧分枝演化成了二歧叶脉，
绝大多数真叶植物又进一步把它升级成了网状叶脉。

@tamer-figure!['megaphyll "二歧分枝真叶植物支序简图"]{@(stone-image "biology/terminalia-molinetii/megaphyll.png" #:scale 0.5)}

@fig-ref{megaphyll}罗列了真叶植物中依然保留有明显二歧分枝特点的典型植物。
其中，银杏和铁线蕨忠实地保留了祖先特征，
你可以清晰地看到它们的叶脉纹路。
作为家喻户晓的活化石，
银杏叶也很好的佐证了蹼化过程确实存在：
蹼化不完全就会留下缺口。
有趣的是，咋一看，
银杏叶和某些品种的铁线蕨叶就是异父异母的亲兄弟。
因此，在英文语境里，
银杏和铁线蕨的俗称都是“少女发丝”(Maidenhair)。

种子植物里的星叶草是个怪胎，
植物学家尚不清楚它们为啥舍弃了更先进的网状叶脉、又重拾了二歧叶脉，
但这个特征很可能是特殊环境下独立演化的结果，
而非远古基因的直接延续。

最后，我们慎重考察一下蕨类植物中的松叶蕨。
仅从外观上看，鳞状叶、无根、茎轴是标准二歧分枝，
像极了@tech{小型叶}演化早期的过渡物种。
但是，分子生物学承认它是真叶植物中早期分化的独特类群。
因此，这种萌萌的小生物可以作为@tech{小型叶}起源的想象依据，
但它的真实生活轨迹很可能是遭到了环境毒打，
不得不退化成简单形态苟活。

@handbook-scenario{闭幕}

怎么样，读完本文之后走在路上，
是不是觉得路边的植物更亲切了呢？
可以适当驻足观察一下，说不定会有意外惊喜。
比如，真实的植物往往是混合策略生长，
在不同时间、不同位置可能表现出不同的模式；
再比如，
行道树的分叉点附近是不是都带着被人类园丁折磨的伤疤？
猜猜看它们背后的故事。

计算机科学之所以偏爱二叉树，恰恰也是因为它原始、简单、有效。
透视一棵树，你能看到一股股物质流穿梭在一个个分枝节点简；
透视一个软件，你同样能看到一股股数据流穿梭在一棵棵二叉树上。

本来觉得这就是一个普通考据文，结果内容越挖越多。
限于篇幅，本文就先草率结束吧，
以后有机会再展开说说植物形态中的其他数学奥秘。

@handbook-reference[]
