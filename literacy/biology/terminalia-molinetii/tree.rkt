#lang typed/racket/base

(provide (all-defined-out))

(require geofun/vector)
(require geofun/markup)

(require racket/string)

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
(define major-node-pen : Pen (desc-stroke #:color 'DodgerBlue #:width 2))
(define minor-node-pen : Pen (desc-stroke #:color 'Grey #:width 0.5))
(define parent-node-pen : Pen (desc-stroke #:color 'RoyalBlue #:width 0.5))
(define extinct-node-pen : Pen (desc-stroke #:color 'Crimson #:width 0.5))
(define special-node-pen : Pen (desc-stroke #:color 'Purple #:width 2))
(define separator-pen : Pen (desc-stroke #:color 'DarkGrey #:width 1.5 #:dash 'long-dash))

(define species-name-font : Font (desc-font #:size 'x-large))
(define species-nickname-font : Font (desc-font #:size 'large))
(define clade-name-font : Font (desc-font #:size 'normal #:weight 'bold))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
(define $nat : (-> Number Symbol)
  (lambda [n]
    (string->symbol (number->string n))))

(define make-expr-node : Geo-Track-Anchor->Sticker
  (lambda [anchor pos Width Height]
    (geo-cc-superimpose (geo-circle 16 #:stroke major-node-pen #:fill 'Azure)
                        (geo-text anchor #:color black))))

(define make-call-node : Geo-Track-Anchor->Sticker
  (lambda [anchor pos Width Height]
    (define-values (text tag) (dia-anchor-extract anchor))

    (geo-cc-superimpose (geo-circle 16 #:stroke major-node-pen #:fill 'Azure)
                        (geo-markup #:color black
                                    (<span> null text (<sub> (cond [(not tag) "0"]
                                                                   [(not (non-empty-string? text)) "0"]
                                                                   [else (string-ref (keyword->string tag) 0)])))))))

(define make-species-node : Geo-Track-Anchor->Sticker
  (lambda [anchor pos Width Height]
    (define-values (text tag) (dia-anchor-extract anchor))
    (define-values (w h) (values 100 32))

    (case tag
      [(#:^) (make-sticker (geo-cc-stamp #:padding 6.0
                                         (geo-rectangle w h #:stroke major-node-pen #:fill 'Azure)
                                         (geo-text text species-name-font #:color black)) 'cc)]
      [(#:s) (make-sticker (geo-cc-stamp #:padding 6.0
                                         (geo-rectangle w h #:stroke special-node-pen #:fill 'Lavender)
                                         (geo-text text species-name-font #:color black)) 'cc)]
      [(#:†) (make-sticker (geo-cc-stamp #:padding 6.0
                                         (geo-rectangle w h #:stroke extinct-node-pen #:fill 'Snow)
                                         (geo-text (string-append "†" text) species-name-font #:color 'Firebrick)) 'cc)]
      [(#:n) (geo-text text species-nickname-font #:color 'DimGray)]
      [(#:c) (if (char=? (string-ref text 0) #\真)
                 (make-sticker (geo-hc-append (geo-text (substring text 0 1) clade-name-font #:color 'ForestGreen)
                                              (geo-text (substring text 1) clade-name-font #:color black))
                               'rb -4.0)
                 (make-sticker (geo-text text clade-name-font #:color black) 'rb -4.0))]
      [(#:_) (make-sticker (geo-cc-stamp #:padding 6.0
                                         (geo-rectangle w h #:stroke minor-node-pen #:fill 'WhiteSmoke)
                                         (geo-text text species-name-font #:color grey)) 'cc)]
      [(#:--) (make-sticker (let ([subtexts (string-split text ":")])
                              (geo-vl-append (geo-text (car subtexts) species-nickname-font #:color (pen-color extinct-node-pen))
                                             (geo-hline (+ Width w) 1.0 #:stroke separator-pen)
                                             (geo-text (cadr subtexts) species-nickname-font #:color (pen-color major-node-pen))))
                            'lc)]
      [else (and (non-empty-string? text)
                 (make-sticker (geo-cc-stamp #:padding 6.0
                                             (geo-rectangle w h #:stroke parent-node-pen #:fill 'GhostWhite)
                                             (geo-text anchor species-name-font #:color black)) 'cc))])))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
(define-gomamon! expression [32 (&: 1.85) #:anchor '+] #:-
  [=> (move-left-up 1.25 1 ($nat 7))]
  [=> (move-right-up 1.25 1 '×)
      [=> (move-left-up 1.25 1 ($nat 6))]
      [=> (move-right-up 1.25 1 '-)
          [=> (move-left-up 1.25 1 'div)
              [=> (move-left-up 0.618 1 ($nat 8))]
              [=> (move-right-up 0.618 1 ($nat 4))]]
          [=> (move-right-up 1.25 1 'mod)              
              [=> (move-left-up 0.618 1 ($nat 9))]
              [=> (move-right-up 0.618 1 ($nat 5))]]]])

(define-gomamon! angiosperm [100 42 #:anchor '||] #:-
  (move-right 1.0 '被子植物演化支#c)
  [=> (step-up-right 3.5 1 '蔷薇类演化支#c)
      [=> (step-up-right 2 1 '锦葵类演化支#c)
          [=> (step-up-right 1.25 1 '桃金娘目#c)
              [=> (move-right 1 '使君子科#c)
                  [=> (step-up-right 1 1 '尖刺榄仁#^)
                      (jump-down 0.75 '矮黑橄榄#n)]
                  [=> (step-down-right 1 1 '其他榄仁属)]]]
          [=> (step-down-right 1.25 1 '无患子目#c)
              [=> (move-right 1 '橄榄科#c)
                  (move-right 1 '橄榄树#_)]]]
      [=> (step-down-right 2 1 '豆类演化支#c)
          [=> (move-right 1 '豆目#c)
              [=> (move-right 1 '豆科#c)
                  [=> [=> (step-up-right 1 1 '匐生科槐#^)
                          (jump-down 0.75 '|Sophora prostrata#n|)]
                      [=> (step-down-right 1 1 '其他槐属)]]]]]]
  [=> (step-down-right 3.5 1 '菊类演化支#c)
      [=> (move-right)
          [=> (step-up-right 1.5 1 '菊目#c)
              [=> (move-right 1 '雪叶木科#c)
                  [=> (step-down-right 1 1 'Korokio#^)
                      (jump-up 0.74 '铁丝网灌木#n)]
                  [=> (step-up-right 1 1 '|其他 Corokia|)]]]
          [=> (step-down-right 1.5 1 '唇形目#c)
              (move-right 1 '木犀科#c)
              (move-right 1 '油橄榄#_)]]])

(define-gomamon! dichotomous-plant [100 42 #:anchor '||] #:-
  (move-right 0.5 '多孢植物#c)
  [=> (step-up-right 1 0.75 '霍尼蕨#†)]
  [=> (step-down-right 1 0.25)
      [=> (step-up-right 1 1 '阿格劳蕨#†)]
      [=> (step-down-right 1 0.65 '维管植物#c)
          [=> (step-up-right 1 1 '莱尼蕨#†)]
          [=> (step-down-right 2 0.7 '真维管植物#c)
              [=> (step-up-right 1 0.8 '石松类群#c)
                  [=> (step-up-right 1 0.75 '工蕨属#†)]
                  [=> (step-down-right 0.5 0.25)
                      [=> (step-up-right 0.5 0.75 '石松目#^)]
                      [=> (step-down-right 1.0 0.25)
                          [=> (step-down-right 0.5 0.75 '水韭目#^)]
                          [=> (step-up-right 0.5 0.75 '卷柏目#^)]]]]
              [=> (step-down-right 2.0 1.75 '真叶植物)]]]])

(define-gomamon! megaphyll [100 42 #:anchor '||] #:-
  (move-right 0.54 '真叶植物#c)
  [=> (step-up-right 4.5 0.6 '三枝蕨类#†)]
  [=> (step-down-right 0.5 0.21)
      [=> (step-up-right 2.5 0.75 '蕨类植物#c)
          [=> (step-up-right 1.25 0.75 '瓶尔小草亚纲#c)
              (move-right 2.75 '松叶蕨目#^)
              (jump-down 0.75 '|[次生退化]|#n)]
          [=> (step-down-right 1.0 0.75 '水龙骨亚纲#c)
              [=> (step-up-right 0.75 5.5 '铁线蕨属#^)]
              [=> (step-down-right 0.75 0.75 '其他二歧叶脉真蕨)]]]
      [=> (step-down-right 3.5 0.25)
          [=> (step-up-right 2.0 0.85 '裸子植物#c)
              (move-right 0.65 '银杏门#c)
              [=> (step-up-right 0.75 1.5 '银杏属#^)]
              [=> (step-down-right 0.75 0.75 '其他已灭绝银杏#†)]]
          [=> (step-down-right 1.75 5.0 '被子植物#c)
              [=> (move-right 0.75 '星叶草科#s)
                  (jump-down 0.75 '|[可能趋同演化]|#n)]]]])

(define-gomamon! call-tree [32 (&: 2.0) #:anchor 'FF] #:-
  [=> (move-left-down 2.5 1 'FF#1L)
      [=> (move-left-down 1.25 1 'FF#2LL)
          [=> (move-left-down 0.6 1 'FF#3LLL)]
          [=> (move-right-down 0.6 1 'FF#3LLR)]]
      [=> (move-right-down 1.25 1 'FF#2LR)
          [=> (move-left-down 0.6 1 'FF#3LRL)]
          [=> (move-right-down 0.6 1 'FF#3LRR)]]]
  [=> (move-right-down 2.5 1 'FF#1R)
      [=> (move-left-down 1.25 1 'FF#2RL)
          [=> (move-left-down 0.6 1 'FF#3RLL)]
          [=> (move-right-down 0.6 1 'FF#3RLR)]]
      [=> (move-right-down 1.25 1 'FF#2RR)
          [=> (move-left-down 0.6 1 'FF#3RRL)]
          [=> (move-right-down 0.6 1 'FF#3RRR)]]])

(define the-binary-tree
  (geo-frame #:border (desc-border #:color 'Olive)
             #:background 'AliceBlue
             #:padding 4.0 
             (geo-track-stick expression make-expr-node)))

(define the-angiosperm-clade-tree
  (geo-frame #:background 'White #:border #false
             (geo-track-stick angiosperm make-species-node)))

(define the-dichotomous-clade-tree
  (geo-frame #:background 'White #:border #false
             (geo-track-stick dichotomous-plant make-species-node)))

(define the-megaphyll-clade-tree
  (geo-frame #:background 'White #:border #false
             (geo-track-stick megaphyll make-species-node)))

(define the-call-tree (geo-track-stick call-tree make-call-node))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
(module+ main
  the-binary-tree
  (geo-flsize the-binary-tree)
  (geo-aspect-ratio the-binary-tree)
  
  the-call-tree

  the-angiosperm-clade-tree
  (geo-flsize the-angiosperm-clade-tree)

  the-dichotomous-clade-tree
  the-megaphyll-clade-tree
  (geo-flsize the-megaphyll-clade-tree))
