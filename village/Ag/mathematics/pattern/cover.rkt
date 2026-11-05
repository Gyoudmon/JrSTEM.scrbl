#lang typed/racket/base

(provide (all-defined-out))

(require geofun/vector)
(require plotfun/line)

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
(define darkcyan-style (make-plot-mark-style #:pin-length 0.0 #:gap-length (&% 200) #:gap-angle pi/2 #:color 'DarkCyan))

(define fib-desc : Plot-Mark->Description
  (lambda [pt datum font color transform]
    (define n (real->double-flonum (real-part pt)))
    (define unit (plot-xunit transform n))
    (define c (rgb* color (/ (+ n 1.0) 8.0)))
    (define arrow (geo-arrow 4.0 unit pi/2 #:fill c #:stroke #false))
    (define label (geo-text datum font #:color c))

    (if (< n 1)
        (geo-vc-append #:gapsize 4.0 arrow label)
        (geo-vc-append #:gapsize 4.0
                       arrow
                       (geo-pin* 0.5 0.25 0.5 0.5
                                 (geo-sandglass (* unit 0.618) #:fill c #:stroke #false)
                                 (geo-scale (geo-text (object-name fib) font #:color 'GhostWhite) 0.618))
                       arrow
                       label))))

(define fib : (-> Integer Integer)
  (lambda [n]
    (if (< n 2) n
        (+ (fib (- n 1))
           (fib (- n 2))))))

(define the-cover-image
  (plot-integer-line #:range (cons 0 9)
                     #:style (make-plot-axis-style #:tip (make-plot-axis-tip-style #:positive-margin (&% 6.18) #:negative-margin (&% 0.618)))
                     #:mark-style darkcyan-style
                     #:mark-template (plot-template (&% 220) pi/2 #:desc fib-desc)
                     #:label "n"
                     fib))

(define the-cover-image-for-wechat
  (plot-integer-line #:range (cons 0 9)
                     #:mark-style darkcyan-style
                     #:mark-template (plot-template (&% 220) pi/2 #:desc fib-desc)
                     #:length 200
                     #:label "n"
                     fib))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
(module+ main
  the-cover-image
  the-cover-image-for-wechat)
