#lang typed/racket/base

(provide (all-defined-out))

(require plotfun/cartesian)

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
(define cardioid : (-> Real (Option Real))
  (lambda [θ]
    (* (- 1 (sin θ)) 2.5)))

(define heart-x : (-> Real (Option Real))
  (lambda [θ]
    (* (expt (sin θ) 3) 4)))

(define heart-y : (-> Real (Option Real))
  (lambda [θ]
    (* (- (* 13 (cos θ))
          (* 5 (cos (* 2 θ)))
          (* 2 (cos (* 3 θ)))
          (* 1 (cos (* 4 θ))))
       0.25)))

(define rose-in-rose : (-> Real Real)
  (lambda [θ]
    (* (- 1 (* 3 (sin (* 5 θ)))) -0.5)))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
(define the-cover-image
  (plot-cartesian #:x-range (cons -4.0 +4.0)
                  #:y-range (cons -5.0 +3.0)
                  #:x-grid-style (make-plot-grid-style #:minor-count 1)
                  (polar rose-in-rose #:label "rose" #:label-position 0.72 #:color 'ForestGreen)
                  (parametric heart-x heart-y 0 2pi #:label "heart" #:label-position 0.64 #:color 'Pink)))

(define the-cover-for-wechat
  (plot-cartesian #:x-range (cons -4.0 +4.0)
                  #:y-range (cons -5.0 +3.0)
                  #:x-grid-style (make-plot-grid-style #:minor-count 1)
                  #:width 256
                  (polar rose-in-rose #:label "rose" #:label-position 0.72 #:color 'ForestGreen)
                  (parametric heart-x heart-y 0 2pi #:label "heart" #:label-position 0.64 #:color 'Pink)))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
(module+ main
  the-cover-image
  the-cover-for-wechat)
