#lang typed/racket/base

(provide (all-defined-out))

(require geofun/vector)
(require plotfun/cartesian)

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
(define the-cover-image
  (let* ([self (geo-stickman 128.0 #:body-color 'DeepSkyBlue)]
         [reflected (geo-scale self -0.48 -0.48)])
    (plot-cartesian #:x-range (cons -4 2) #:y-range (cons -2 2)
                    #:hide-x-axis? #true #:hide-y-axis? #true
                    ;#:x-grid-style #false
                    (f:kx+b +0.32 0 -3.6 +1.7 #:label #false #:color black)
                    (f:kx+b -0.34 0 -3.0 +1.5 #:label #false #:color black)
                    (points (list 0) #:color black)
                    (sticker (geo-shear self 0.0 -0.34) -3.2)
                    (sticker (geo-shear reflected 0.0 -0.34) 1.55))))

(define the-cover-image-for-wechat
  (let* ([self (geo-stickman 64.0)]
         [reflected (geo-scale self -0.5 -0.5)])
    (plot-cartesian #:x-range (cons -4 2) #:y-range (cons -2 2)
                    #:hide-x-axis? #true #:hide-y-axis? #true
                    #:x-grid-style #false
                    #:width 200.0
                    (f:kx+b +0.35 0 -3.4 +1.7 #:label #false #:color black)
                    (f:kx+b -0.36 0 -2.8 +1.4 #:label #false #:color black)
                    (points (list 0) #:color black)
                    (sticker (geo-shear self 0.0 -0.35) -3)
                    (sticker (geo-shear reflected 0.0 -0.35) 1.5))))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
(module+ main
  the-cover-image
  the-cover-image-for-wechat
  (geo-flsize the-cover-image-for-wechat))
