#lang scribble/book

@require{literacy.rkt}
@require{coordinates/cover.rkt}

@(require geofun/vector)

@;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
@handbook-title[
 #:documentclass 'amsbook
 #:document-options '(openany oneside)
 #:subtitle "架构师的跨学科课堂"
 #:figure @(geo-scale pattern-cover-image 1.5)
 #:hide-version? #true
 #:author (list "作者： 居老师"
                "微信： mjustem")
 ]{学神札记}

@;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
@texbook-mainmatter[#:docls-book? #true]
@$tex:newcounter[note-latex-anchor]

@include-section{mathematics/pattern/Pythagorean.scrbl}
@include-section{coordinates/4LeafClover.scrbl}
