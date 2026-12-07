#lang typed/racket/base

(provide (all-defined-out))

(require "Pythagorean.rkt")

(require racket/list)

(require geofun/vector)
(require geofun/markup)
(require pltfun/procedure)

(require exprfun/matrix)
(require plotfun/line)

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
(define cell-size : Nonnegative-Flonum 32.0)

(define mtx-layer-style : Mtx-Entry-Theme-Adjuster
  (lambda [style id dat indices]
    (remake-expr-slot-style #:fill-paint 'GhostWhite
                            style)))

(define mtx-half-open-entry-style : Mtx-Entry-Theme-Adjuster
  (lambda [style id dat indices]
    (remake-expr-slot-style #:stroke-color transparent
                            #:fill-paint 'GhostWhite
                            style)))

(define mtx-hl-diagonal-style : Mtx-Entry-Theme-Adjuster
  (lambda [style id dat indices]
    (define r (mtx-idx-row indices))
    (define c (mtx-idx-col indices))
    
    (remake-expr-slot-style #:stroke-color transparent
                            #:fill-paint 'GhostWhite
                            #:font-paint (and (= r c) 'RoyalBlue)
                            style)))

(define mtx-hl-square-style : Mtx-Entry-Theme-Adjuster
  (lambda [style id dat indices]
    (define r (mtx-idx-row indices))
    (define c (mtx-idx-col indices))
    
    (remake-expr-slot-style #:stroke-color transparent
                            #:fill-paint 'GhostWhite
                            #:font-paint (and (or (= r 0) (= c 0))
                                              (exact-integer? (sqrt (assert dat index?)))
                                              (cond [(= r c) black]
                                                    [(= r 0) 'Crimson]
                                                    [(= c 0) 'ForestGreen]
                                                    [else #false]))
                            style)))

(define mtx-construction-style : Mtx-Entry-Theme-Adjuster
  (lambda [style id dat indices]
    (with-asserts ([dat index?])
      (define sqrt? (exact-integer? (sqrt dat)))
      (define r (mtx-idx-row indices))
      (define c (mtx-idx-col indices))
      (define n (+ (max r c) 1))
      (define total (- (* 2 n) 1))
      (define 100% total)
      
      (remake-expr-slot-style #:stroke-color transparent
                              #:fill-paint (rgb* (if (odd? n) 'Snow 'AliceBlue)
                                                 (/ (if (odd? n)
                                                        (if (<= c r) c (- total r))
                                                        (if (<= c r) (- total c) r))
                                                    100%))
                              #:font-paint (and (or (= r 0) (= c 0)) sqrt?
                                                (cond [(= r c) black]
                                                      [(= r 0) 'Crimson]
                                                      [(= c 0) 'ForestGreen]
                                                      [else #false]))
                              style))))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
(define odd-seq : (-> Integer Integer)
  (lambda[n]
    (sub1 (* 2 n))))

(define #:forall (N) make-snake-matrix : (-> Integer (-> Integer N) (Vectorof (Vectorof N)))
  (lambda [n seq]
    (define mtx : (Vectorof (Vectorof N)) (build-vector n (λ [[i : Index]] (make-vector n (seq 0)))))

    (let snake : Void ([n : Integer n])
      (cond [(> n 1)
             (let* ([n-1 (sub1 n)]
                    [lead (add1 (expt n-1 2))]
                    [lead2 (+ lead n-1)])
               (if (even? n)
                   (void (for ([i (in-range n)]) (vector-set! (vector-ref mtx i) n-1 (seq (+ lead i))))
                         (for ([i (in-range n)]) (vector-set! (vector-ref mtx n-1) (- n-1 i) (seq (+ lead2 i)))))
                   (void (for ([i (in-range n)]) (vector-set! (vector-ref mtx n-1) i (seq (+ lead i))))
                         (for ([i (in-range n)]) (vector-set! (vector-ref mtx (- n-1 i)) n-1 (seq (+ lead2 i))))))
               (snake n-1))]
            [else (vector-set! (vector-ref mtx 0) 0 (seq 1))]))
    
    mtx))

(define note-snake-matrix-diagonal : (-> Integer (-> Integer Integer) Geo)
  (lambda [n seq]
    (define mtx : (Vectorof (Vectorof Integer)) (make-snake-matrix n seq))

    (define numbers : (Listof Integer)
      (for/list : (Listof Integer) ([i (in-range n)])
        (vector-ref (vector-ref mtx i) i)))

    (cond [(pair? numbers) (matrix-sequence numbers)]
          [else (geo-blank)])))

(define #:forall (N) note-original-snake-matrix : (->* (Integer (-> Integer N)) ((Option Mtx-Entry-Theme-Adjuster) #:size Nonnegative-Flonum) Geo)
  (lambda [n seq [λstyle mtx-half-open-entry-style] #:size [cell-size cell-size]]
    (geo-lt-superimpose
     ((inst $matrix N) (make-snake-matrix n seq) cell-size #:λstyle λstyle)
     (geo-lt-superimpose* (for/list : (Listof Geo) ([i (in-range 1 n)])
                            (define box-size : Nonnegative-Flonum (* (max 0.0 (exact->inexact (add1 i))) cell-size))
                            (geo-open-rectangle box-size box-size #:open-sides '(l t)))))))

(define #:forall (N) note-snake-matrix : (->* (Integer (-> Integer N))
                                              (#:size Nonnegative-Flonum
                                               #:open-sides (Listof Geo-Side-Choice)
                                               #:show-header? Boolean
                                               (Option Mtx-Entry-Theme-Adjuster)) Geo)
  (lambda [n seq [λstyle mtx-hl-diagonal-style] #:size [cell-size cell-size] #:open-sides [open-sides '(l t)] #:show-header? [show-header? #true]]
    (define r : Nonnegative-Flonum 3.0)
    (define shaft-length : Nonnegative-Flonum (* cell-size 0.16))
    
    (define rarrow : Geo (geo-cc-superimpose (geo-arrow r shaft-length 0.0   #:stroke #false #:fill 'FireBrick)   (geo-blank cell-size)))
    (define uarrow : Geo (geo-cc-superimpose (geo-arrow r shaft-length 3pi/2 #:stroke #false #:fill 'FireBrick)   (geo-blank cell-size)))
    (define darrow : Geo (geo-cc-superimpose (geo-arrow r shaft-length pi/2  #:stroke #false #:fill 'ForestGreen) (geo-blank cell-size)))
    (define larrow : Geo (geo-cc-superimpose (geo-arrow r shaft-length pi    #:stroke #false #:fill 'ForestGreen) (geo-blank cell-size)))

    (geo-rb-superimpose
     ((inst $matrix N) #:row-desc (and show-header? (λ [[r : Index]] (format "行 ~a" r)))
                       #:col-desc (and show-header? (λ [[c : Index]] (format "列 ~a" c)))
                       #:λstyle λstyle
                       (make-snake-matrix n seq) cell-size)
     (geo-lt-superimpose* (for/list : (Listof Geo) ([i (in-range 1 n)])
                            (define box-size : Nonnegative-Flonum (* (max 0.0 (exact->inexact (add1 i))) cell-size))
                            (define box (geo-open-rectangle box-size box-size #:open-sides open-sides))
                            
                            (cond [(even? i)
                                   (geo-rc-superimpose (geo-cb-superimpose box (geo-hc-append* (make-list i rarrow)))
                                                       (geo-vc-append* (make-list i uarrow)))]
                                  [(> i 1)
                                   (geo-cb-superimpose (geo-rc-superimpose box (geo-vc-append* (make-list i darrow)))
                                                       (geo-hc-append* (make-list i larrow)))]
                                  [else (geo-lt-superimpose (geo-cb-superimpose (geo-rc-superimpose box darrow) larrow)
                                                            (geo-open-rectangle cell-size cell-size #:open-sides open-sides))]))))))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
(define matrix-sequence : (-> (Pairof Integer (Listof Integer)) Geo)
  (lambda [ns]
    (define color (rgb* 'RoyalBlue))
    (define extra-color (rgb* 'ForestGreen))
    
    (define-values (arrows numbers)
      (for/fold ([arrows : (Listof Geo) null]
                 [numbers : (Listof Geo) (list (note-number (car ns) black))]
                 [prev : Integer (car ns)]
                 #:result (values (reverse arrows) (reverse numbers)))
                ([n (in-list (cdr ns))])
        (define arrow (note-arc-arrow (format "+~a" (- n prev)) (if (> n 42) extra-color color) cell-size))
        (define number (note-number n black))
        
        (values (cons arrow arrows)
                (cons number numbers)
                n)))
    
    (geo-vl-append (geo-inset (geo-hc-append* #:gapsize (+ (font-size monofont) 2.0) arrows) 4.0 0.0 4.0 12.0)
                   (geo-table (length ns) numbers 'cc 'cc cell-size))))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
(define darkcyan-style (make-plot-mark-style #:pin-length 0.0 #:gap-length (&% 200) #:gap-angle pi/2 #:color 'Plum))

(define snake-desc : Plot-Mark->Description
  (lambda [pt datum font color transform]
    (define n (real->double-flonum (real-part pt)))
    (define unit (plot-xunit transform n))
    (define c (rgb* color))
    (define arrow (geo-arrow 4.0 (* unit 0.25) pi/2 #:fill c #:stroke #false))
    (define label (geo-text datum font #:color 'RoyalBlue))

    (if (< n 1)
        (geo-vc-append #:gapsize 4.0 arrow label)
        (geo-vc-append #:gapsize 4.0
                       arrow
                       (geo-scale (plt-procedure #:body-fill c
                                                 #:io-width (* unit 0.618)
                                                 (<span> null "a" (<a:sub> "n")) #(| |) #(||))
                                  0.5)
                       arrow
                       label))))

(define odd-seq-line
  (plot-integer-line #:range (cons 0 12)
                     #:style (make-plot-axis-style #:tip (make-plot-axis-tip-style #:positive-margin (&% 6.18) #:negative-margin (&% 0.618)))
                     #:mark-style darkcyan-style
                     #:mark-template (plot-template (&% 220) pi/2 #:desc snake-desc #:shape 'bullet)
                     #:ticks (plot-fixed-ticks 0 12 1)
                     #:length 750.0
                     #:label "n"
                     odd-seq))

(define idx-matrix : Geo
  ((inst note-snake-matrix Integer) 11 values mtx-hl-square-style #:size 36.0))

(define constrution
  (geo-vl-append* #:gapsize 32.0
                  (for/list : (Listof Geo) ([n (list 3 4 5 6)])
                    ((inst note-snake-matrix Integer) n values mtx-construction-style))))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
(define banner.plot : Geo
  (plot-integer-line #:range (cons 0 6)
                     #:style (make-plot-axis-style #:tip (make-plot-axis-tip-style #:positive-margin (&% 16) #:negative-margin (&% 0.618)))
                     #:mark-style darkcyan-style
                     #:mark-template (plot-template (&% 220) pi/2 #:desc snake-desc #:shape 'bullet)
                     #:ticks (plot-fixed-ticks 0 12 1)
                     #:length 300.0
                     #:label "n"
                     odd-seq))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
(module+ main
  idx-matrix
  constrution

  (let ([shx (cos 5pi/6)]
        [shy (sin pi/6)])
    (geo-vc-append #:gapsize -600.0
                   (geo-shear ((inst note-snake-matrix Integer) 8 odd-seq mtx-layer-style #:open-sides null #:show-header? #false) shx shy)
                   (geo-shear ((inst note-snake-matrix Integer) 8  values mtx-layer-style #:open-sides null #:show-header? #false) shx shy)))
  
  (note-original-snake-matrix 8 odd-seq)
  (note-snake-matrix-diagonal 11 odd-seq)
  odd-seq-line

  banner.plot)
