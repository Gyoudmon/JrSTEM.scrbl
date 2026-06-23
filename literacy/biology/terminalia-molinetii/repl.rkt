#lang typed/racket/base

(provide (all-defined-out))

(require geofun/vector)
(require geofun/palette)
(require geofun/markup)
(require diafun/activity)

(require geofun/digitama/track/renamon/primitive)

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
(define-renamon-rule! FF #:= FF FF #:- (f #:~@))
(define-renamon-rule! TR #:= FF [=> + TR] [=> - TR] [=> FF TR] #:- (f #:~))
(define-renamon-generator! colorful-tree #:- TR)

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
(define palette : Palette-Index->Colors the-plot-oklch-palette)

(define make-colorful-trunk : (-> (-> Renamon Float-Complex Float-Complex Geo))
  (lambda []
    (define next-trunk-color (palette-generator-create palette #:lightness-scale 0.98))
    
    (λ [self start end]
      (geo-hline #:stroke (desc-stroke #:color (next-trunk-color) #:width 1.0 #:cap 'round #:scalable? #false)
                 (magnitude (- end start)) 1.0))))

(define make-colorful-node : (-> (-> Renamon Float-Complex Geo))
  (lambda []
    (define next-trunk-color (palette-generator-create palette #:lightness-scale 0.85))
    
    (λ [self pos]
      (geo-ellipse #:stroke #false #:fill (next-trunk-color)
                   1.0 2.0))))

(define new-plain-renamon : (->* () (Real-Length Index) Renamon)
  (lambda [[stepsize 4.0] [seq 1]]
    (make-renamon #:stroke (cdr (palette seq))
                  stepsize)))

(define new-renamon : (->* () (Real-Length) Renamon)
  (lambda [[stepsize 8.0]]
    (make-renamon #:make-ribbon (make-colorful-trunk)
                  #:make-avatar (make-colorful-node)
                  #:angle pi/6
                  stepsize)))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
(define tr-comment-colorize : Dia-Note-Block-Theme-Adjuster
  (lambda [style id stereotype]
    (case stereotype
      [(#:update) (remake-dia-block-style style #:stroke-color 'Crimson #:fill-paint 'Snow)])))

(define-activity-diagram! tr.act
  #:parameterize ([default-act-block-width 80.0]
                  [default-act-block-height 32.0]
                  ;[default-act-block-padding (&L 0.1618 'em)]
                  [default-dia-note-block-theme-adjuster tr-comment-colorize])
  #:let ([apex-pin (geo-inset (geo-square 8 #:stroke (desc-stroke #:color 'ForestGreen #:width 2.0)) 4.0)])
  #:grid-width (&: 2) #:grid-height (&% 42.0)
  [#:frame 'White] #:-
  (move-down 1.75 '#:顶芽)
  [=> (jump-left 1.5 '@R.)
      (move-right '#:顶芽 #false "所有枝条")]
  [=> (move-down 0.75 '-+)
      [=> (move-right 0.75 'F (list "[0阶]" apex-pin))
          (move-right 0.75 '$)]
      [=> (move-down 1.75 'FF#a (list " [阶 > 0]" apex-pin))
          (move-down 1.00 '-==== apex-pin)
          [=> (step-left-down  0.8 1.0 '#:左新芽 #false '#:分化)
              (move-down 1.0 '\\+)
              (move-down 1.0 '@R#L apex-pin)]
          [=> (step-right-down 0.8 1.0 '#:右新芽 #false '#:分化)
              (move-down 1.0 '\\-)
              (move-down 1.0 '@R#R apex-pin)]
          [=> (move-down 2.0 'FF#b apex-pin)
              (move-down 1.0 '@R apex-pin)]]]

  (jump-to +0.5i)
  (jump-leftward 1.25 '#:.lt)
  (move-right 2.0)
  (move-rightward 0.45 #false (<a:b> "TR 规则\n参数：阶"))
  (turn-right-down)
  (move-downward 8.0)
  (turn-down-left)
  (move-left '#:.lt)
  (turn-left-up)
  (move-upward '#:.lt)
  (turn-up-right)
  
  (note #:stereotype 'update
        0+3.5i 0.6 pi "阶 自动递减")
  
  (note '-==== 1.2 -pi/4
        "忽略顶端优势"
        "则三线并行"
        "阶 各自独立"))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
(module+ main
  (geo-hb-append* #:gapsize 32.0
                  (for/list : (Listof Geo) ([order (in-range 0 5)])
                    (colorful-tree*! #:angle pi/6 #:order order
                                     (new-renamon 16.0))))
  tr.act
  (geo-flsize tr.act))
