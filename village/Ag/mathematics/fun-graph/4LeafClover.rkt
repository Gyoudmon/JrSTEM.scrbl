#lang typed/racket/base

(provide (all-defined-out))

(require geofun/vector)
(require plotfun/cartesian)

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
(define mathfont : Font (desc-font #:family 'math #:size 'large))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
(define (circle [θ : Real]) : (Option Real)
  (+ (cos θ)
     (sin θ)))

(define (y-ring [θ : Real]) : (Option Real)
  (+ (abs (cos θ))
     (sin θ)))

(define (x-ring [θ : Real]) : (Option Real)
  (+ (cos θ)
     (abs (sin θ))))

(define (omega [θ : Real]) : (Option Real)
  (+ (abs (cos θ))
     (abs (sin θ))))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
(define xyrange (cons -1.5 +1.5))
(define tick-engine (plot-fixed-ticks '(-3 -2 -1 0 1 2 3)))
(define grid-style (make-plot-grid-style #:minor-count 1))

(define circle.plot
  (plot-cartesian #:x-range xyrange #:y-range xyrange
                  #:x-grid-style grid-style
                  #:width 300.0
                  #:frame white
                  (polar circle #:label #false)
                  (points (list +1/2+1/2i) #:color black)))

(define y-symmetry.plot
  (plot-cartesian #:x-range xyrange #:y-range xyrange
                  #:x-grid-style grid-style
                  #:width 300.0
                  #:frame white
                  (polar circle #:width 1.0 #:color grey #:dash 'dot #:label #false)
                  (polar y-ring -pi/4 (+ pi pi/4) #:label #false)
                  (points (list +1/2+1/2i) #:color black)
                  (points (list -1/2+1/2i) #:color 'DimGrey)))

(define x-symmetry.plot
  (plot-cartesian #:x-range xyrange #:y-range xyrange
                  #:x-grid-style grid-style
                  #:width 300.0
                  #:frame white
                  (polar circle #:width 1.0 #:color grey #:dash 'dot #:label #false)
                  (polar x-ring (- 3pi/4) (+ 3pi/4) #:label #false)
                  (points (list +1/2+1/2i) #:color black)
                  (points (list +1/2-1/2i) #:color 'DimGrey)))

(define omega.plot
  (plot-cartesian #:x-range xyrange #:y-range xyrange
                  #:x-grid-style #false
                  #:frame white
                  (polar circle #:width 1.0 #:color grey #:dash 'short-dash #:label #false)
                  (polar omega #:label (geo-text " Ω") #:label-position 0.9)
                  (lines (list 1 +i) #:width 1.0 #:color black #:dash 'short-dash #:marker the-bullet.mrk)
                  (sticker (geo-text "Θ") +1/2+1/2i #:color black #:offset -8-8i)
                  (sticker (geo-text "M" mathfont) +1 #:color black #:offset +12i)
                  (sticker (geo-text "N" mathfont) +i #:color black #:offset +12)
                  (points (list +1/2+1/2i) #:color black)))

(define distance.plot
  (plot-cartesian #:x-range (cons -3.5 1.5) #:y-range (cons -3.5 1.5)
                  #:x-ticks tick-engine
                  #:x-grid-style grid-style
                  #:frame white
                  (polar omega #:label (geo-text " Ω") #:label-position 0.9)
                  (f:kx+b -1 -3 #:label (geo-text " l" mathfont) #:label-position 0.05 #:label-placement 'right)
                  (f:kx+b 1 0 -3.25 1.25 #:color grey #:dash 'long-dash #:label #false)
                  (points (list 1+i -1-i -1.5-1.5i) #:color black)
                  (sticker (geo-text "A" mathfont) -1.0-1.0i #:color black #:offset -12)
                  (sticker (geo-text "A'" mathfont) 1.0+1.0i #:color black #:offset +12)
                  (sticker (geo-text "P" mathfont) -1.5-1.5i #:color black #:offset -12)))

(define lin2dots.plot
  (plot-cartesian #:x-range (cons -2.0 2.0) #:y-range (cons 0.0 1.5)
                  #:x-grid-style grid-style
                  #:frame white
                  (polar omega 0 pi #:label #false)
                  (f:kx+b 1 0 #:label (geo-text " y = x" mathfont) #:color grey #:dash 'long-dash #:label-position 0.9)
                  (f:kx+b 1/2 0 #:label (geo-text " y = 0.5x" mathfont) #:color grey #:dash 'long-dash #:label-position 0.9)
                  (points (list -2 -6/5+3/5i) #:color grey)
                  (points (list 2) #:color black)
                  (lines (list 0 6/5+3/5i 2) #:marker the-bullet.mrk)
                  (lines (list -6/5+3/5i 6/5+3/5i) #:color grey #:dash 'long-dash #:width 1.0)
                  (sticker (geo-text "A'" mathfont) -6/5+3/5i #:color 'DimGrey  #:offset -12.0)
                  (sticker (geo-text "B'" mathfont) -2.0 #:color 'DimGrey #:offset +12i)
                  (sticker (geo-text "A" mathfont)  +6/5+3/5i #:color black #:offset +12.0)
                  (sticker (geo-text "B" mathfont)  +2.0 #:color black #:offset +12i)))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
(module+ main
  (newline)
  (geo-hc-append circle.plot y-symmetry.plot x-symmetry.plot)
  (geo-hb-append omega.plot distance.plot lin2dots.plot))
