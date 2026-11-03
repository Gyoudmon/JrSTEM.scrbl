#lang scribble/book

@require{literacy.rkt}
@require{coordinates/cover.rkt}

@(require geofun/vector)

@;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
@handbook-title[
 #:documentclass 'amsbook
 #:document-options '(openany oneside)
 #:subtitle "架构师的跨学科课堂·学神札记"
 #:figure @(geo-scale pattern-cover-image 1.5)
 #:hide-version? #true
 ]{古典几何}

@;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
@texbook-frontmatter[#:docls-book? #true]

@handbook-preface-section{序}

本卷隶属于《学神札记》系列教学作品，
聚焦于欧几里德几何中的平面与立体图形，
以及支撑它们的公理、定理与推理体系。
与其他合集不同的是，
古典几何的训练目标极大可能不会延续到大学。

@handbook-smart-table[#:phantom? #true]
@texbook-mainmatter[#:docls-book? #true]

@$tex:newcounter[note-latex-anchor]

@include-section{coordinates/4LeafClover.scrbl}

@texbook-appendix{附录}

@;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
@handbook-bonus-appendix[#:bibliography-section? #false]
