#lang typed/racket/base

(provide (all-defined-out))

(require geofun/markup)
(require plotfun/cartesian)

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
(define (circle [θ : Real]) : (Option Real)
  (+ (cos θ)
     (sin θ)))

(define (y-symmetry [θ : Real]) : (Option Real)
  (+ (abs (cos θ))
     (sin θ)))

(define (clover [θ : Real]) : (Option Real)
  (+ (abs (cos θ))
     (abs (sin θ))))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
(define xyrange (cons -1.5 +1.5))

(define pattern-cover-image
  (plot-cartesian #:x-range xyrange #:y-range xyrange #:x-grid-style (make-plot-grid-style #:minor-count 1)
                  (polar #:label-position 0.81
                         #:label-placement 'left
                         #:label (<span> null "x" (<sup> "2") " + y" (<sup> "2") " = |x| + |y|")
                         clover)
                  (polar #:width 0.5
                         #:color 'DimGrey
                         #:label-position 0.32
                         #:label-placement 'right
                         #:label (<span> null "x" (<sup> "2") " + y" (<sup> "2") " = x + y ")
                         circle)
                  (polar #:width 1.0
                         #:label-position 0.618
                         #:label-placement 'right
                         #:label (<span> null " x" (<sup> "2") " + y" (<sup> "2") " = |x| + y")
                         y-symmetry -pi/4 (+ pi pi/4))
                  (points (list 1 +i -1 -i))
                  (points (list 1/2+1/2i) #:color black)))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
(module+ main
  pattern-cover-image)
