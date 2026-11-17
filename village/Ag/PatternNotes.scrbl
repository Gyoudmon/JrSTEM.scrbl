#lang scribble/book

@require{literacy.rkt}
@require{mathematics/pattern/cover.rkt}

@(require geofun/vector)

@;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
@handbook-title[
 #:documentclass 'amsbook
 #:document-options '(openany oneside)
 #:subtitle "架构师的跨学科课堂·学神札记"
 #:figure @(geo-scale the-cover-image 1.5)
 #:hide-version? #true
 ]{模式与结构}

@;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
@texbook-frontmatter[#:docls-book? #true]

@handbook-preface-section{序}

本卷隶属于《学神札记》系列教学作品，
聚焦于从图形、数字和实际问题中发现事物之间的内在联系，并用数学语言表达出来，
为以后深入学习代数、函数、排列组合、数论等内容做铺垫。

在科学实验、数据分析和计算机科学中,
从有限的数据中寻找模式、总结规律并预测后续结果,
本就是十分常见的探究方式。

@handbook-smart-table[#:phantom? #true]
@texbook-mainmatter[#:docls-book? #true]

@$tex:newcounter[note-latex-anchor]

@include-section{mathematics/pattern/partner.scrbl}
@include-section{mathematics/pattern/table-chairs.scrbl}
@include-section{mathematics/pattern/Pythagorean.scrbl}
@include-section{mathematics/pattern/SquareSpiral.scrbl}

@texbook-appendix{附录}

@;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
@handbook-bonus-appendix[#:bibliography-section? #false]
