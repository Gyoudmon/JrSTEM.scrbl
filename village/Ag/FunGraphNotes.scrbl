#lang scribble/book

@require{literacy.rkt}
@require{mathematics/fun-graph/cover.rkt}

@(require geofun/vector)

@;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
@handbook-title[
 #:documentclass 'amsbook
 #:document-options '(openany oneside)
 #:subtitle "架构师的跨学科课堂·学神札记"
 #:figure @(geo-scale pattern-cover-image 1.5)
 #:hide-version? #true
 ]{函数与图像}

@;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
@texbook-frontmatter[#:docls-book? #true]

@handbook-preface-section{序}

本卷隶属于《学神札记》系列教学作品，
聚焦于函数及其图像的双向互译，
尤其鼓励读者有意识训练自己的手绘函数图像能力，
从而内化为对代数符号和结构的直觉。
为以后深入学习函数、解析几何、微积分等内容做铺垫。

@handbook-smart-table[#:phantom? #true]
@texbook-mainmatter[#:docls-book? #true]

@$tex:newcounter[note-latex-anchor]

@include-section{mathematics/fun-graph/4LeafClover.scrbl}

@texbook-appendix{附录}

@;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
@handbook-bonus-appendix[#:bibliography-section? #false]
