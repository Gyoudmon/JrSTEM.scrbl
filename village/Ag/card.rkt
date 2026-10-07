#lang typed/racket/base

(provide (all-defined-out))

(require geofun/vector)
(require geofun/avatar)

(require digimon/format)

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
(define-type Geo-Problem-Keywords (U (Listof Any) (Pairof (Listof Any) Positive-Index)))

(define mini-logo (bacteriophage-logo 128.0 #:sheath-length 0.0))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
(define titlefont (desc-font #:size 'xx-large #:family 'kai))
(define monofont (desc-font #:size 'large #:family 'serif))
(define boldfont (desc-font #:size 'large #:family 'fangsong #:weight 'bold))
(define border-pen (desc-stroke #:width 2.0 #:color 'Azure #:cap 'round #:join 'round #:opacity 0.618))
(define line-pen (desc-stroke #:width 1.0 #:color 'DodgerBlue #:opacity 0.618))
(define head-brush (desc-brush #:color 'AliceBlue))
(define body-brush (desc-brush #:color 'GhostWhite))

(define dot-radius : Positive-Flonum 4.0)
(define column-gap : Positive-Flonum 8.0)
(define row-gap : Positive-Flonum 4.0)
(define kw-column-gap : Positive-Flonum 6.0)

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
(define geo-problem-info : (->* (Any (U String (Listof String)) String (U (Pairof Natural Natural) String)
                                     Geo-Problem-Keywords Geo-Problem-Keywords Geo-Problem-Keywords Geo-Problem-Keywords)
                                (#:default-ncol Positive-Index #:max-width Nonnegative-Real #:save-as (Option Path-String))
                                (-> Any Geo))
  (lambda [#:default-ncol [ncol 3] #:max-width [max-width +inf.0] #:save-as [basename #false]
           stitle aha-moment sdate grades disciplines concepts literacy methods]
    (define sgrades : String
      (cond [(string? grades) grades]
            [else (format "~a - ~a 年级"
                          (car grades)
                          (cdr grades))]))

    (define aha-moments : (Listof String)
      (cond [(string? aha-moment) (~string-lines aha-moment)]
            [else aha-moment]))
    
    (define-values (grade-row grade-nrow) (geo-problem-field "适配读者" sgrades #x2E8B3C))
    (define-values (interdisciplinary-row interdisciplinary-nrow) (geo-problem-keywords "学科交叉" disciplines ncol #x8FBA88))
    (define-values (concept-row concept-nrow) (geo-problem-keywords "知识锚点" concepts ncol #xB5CBE0))
    (define-values (literacy-row literacy-nrow) (geo-problem-keywords "核心素养" literacy ncol #x5D82A8))
    (define-values (method-row method-nrow) (geo-problem-keywords "方法工具" methods ncol #x41658F))
    (define-values (challenge-row challenge-nrow) (geo-problem-keywords "顿悟时刻" aha-moments 1 'Crimson))

    (define rows : (Listof (Listof Geo))
      (for/list : (Listof (Listof Geo)) ([row (in-list (list grade-row interdisciplinary-row concept-row literacy-row method-row challenge-row))]
                                         #:when (pair? row))
        row))
    
    (define info-table : Geo (geo-table* rows '(rc lc) '(ct) column-gap row-gap))
    (define-values (width height) (geo-flsize info-table))
    (define fwidth (+ width column-gap column-gap))
    (define fheight (+ height column-gap column-gap column-gap column-gap))
    
    (define nrow : Natural (+ grade-nrow interdisciplinary-nrow concept-nrow literacy-nrow method-nrow challenge-nrow))
    (define line-height : Flonum (/ (+ height row-gap) (real->double-flonum nrow)))
    
    (define frame : Geo
      (geo-open-rectangle #:stroke border-pen #:line-stroke line-pen #:fill body-brush
                          #:hline-span (&: (/ width fwidth))
                          #:hlines (for/list : (Listof Real) ([i (in-range (add1 nrow))])
                                     (+ (* (- fheight height) 0.4)
                                        (* i line-height)))
                          #:open-sides (make-geo-open-sides #:top-span (&% 100) #:bottom-span (&% 0)
                                                            #:right-span (&% 0) #:left-span (&% 0))
                          fwidth fheight))

    (define head : Geo (geo-blank width (* line-height 2.0)))
    (define title : Geo
      (let ([logo (geo-scale mini-logo (/ (font-size titlefont) (geo-height mini-logo)))])
        (geo-hb-append #:gapsize column-gap
                       logo
                       (geo-dsfit (geo-text stitle titlefont)
                                  (- (geo-width head) (geo-width logo) column-gap)
                                  0.0))))
    
    (λ [wc]
      (define stamp : Geo
        (geo-hc-append #:gapsize column-gap
                       (geo-text wc monofont #:ink? #true)
                       (geo-text "|" monofont #:ink? #true)
                       (geo-text sdate monofont #:ink? #true)))

      (define the-card : Geo
        (geo-vc-append (geo-frame #:border border-pen
                                  #:background head-brush
                                  #:padding column-gap
                                  (geo-rb-superimpose stamp (geo-lt-superimpose head title)))
                       (geo-cc-superimpose frame info-table)))

      (when (and basename)
        (geo-save #:format 'png
                  (geo-scale the-card 2.0)
                  (build-path (current-directory) "compiled" "graphics"
                              (path-replace-suffix basename #".png"))))
      
      (geo-dsfit the-card max-width 0))))

(define geo-problem-field : (-> String Any Color (Values (Listof Geo) Natural))
  (lambda [name kw color]
    (cond [(not kw) (values null 0)]
          [else (values (list (geo-hc-append #:gapsize column-gap
                                             (geo-circle dot-radius #:stroke #false #:fill color)
                                             (geo-text name boldfont))
                              (geo-text kw monofont))
                        1)])))

(define geo-problem-keywords : (-> String Geo-Problem-Keywords Positive-Index Color (Values (Listof Geo) Natural))
  (lambda [name kws ncol color]
    (define-values (keywords n)
      (cond [(list? kws) (values kws ncol)]
            [else (values (car kws) (cdr kws))]))
    
    (cond [(null? keywords) (values null 0)]
          [else (values (list (geo-hc-append #:gapsize column-gap
                                             (geo-circle dot-radius #:stroke #false #:fill color)
                                             (geo-text name boldfont))
                              (geo-table n (for/list ([kw (in-list keywords)])
                                                (geo-text kw monofont))
                                         'lc 'cc kw-column-gap row-gap))
                        (let-values ([(nrow r) (quotient/remainder (length keywords) n)])
                          (+ nrow (if (> r 0) 1 0))))])))
  
;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
(module+ main
  ((geo-problem-info #:default-ncol 3 #:save-as "card"
                     "鹅卵石正方形问题" "离散 -> 连续的极限思想"
                     "2026-10-02" (cons 6 12)
                     (list "语文" "数学" "计算机科学")
                     (list "序列" "数列求和")
                     (list "数学抽象" "概念表征" "几何直观")
                     (cons (list "数形结合" "代数运算" "类比" "极限") 2))
   "1,000 Words"))
