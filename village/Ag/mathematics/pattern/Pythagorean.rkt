#lang typed/racket/base

(provide (all-defined-out))

(require racket/list)
(require geofun/vector)
(require geofun/palette)

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
(define r : Nonnegative-Flonum 4.0)
(define cobblestone (geo-circle r #:stroke #false #:fill black))
(define hl-colors (build-list 6 (λ [[i : Index]] (car (the-plot-oklch-palette i)))))
(define monofont (default-font))

(define triangle-number : (-> Positive-Byte String)
  (lambda [n]
    (number->string (quotient (* n (add1 n)) 2))))

(define note-arc-arrow : (->* (String Color Real) (Color Real Flonum) Geo)
  (lambda [delta-label color hunit [lbl-color color] [vunit hunit] [position 0.5]]
    (geo-path #:stroke color
              #:labels (make-geo-path-label delta-label position #:color lbl-color)
              #:target-tip the-arrow.mrk
              (list (list 0.0 (make-rectangular (* 0.5 hunit) (* -0.42 vunit)) hunit)))))

(define note-number : (-> Integer Color Geo)
  (lambda [n color]
    (define digit (geo-text n monofont #:color color #:ink? #true))
    
    (geo-cc-superimpose (geo-rectangle (font-size monofont) (+ (geo-height digit) 2.0) #:stroke #false)
                        digit)))

(define pythagorean-square : (->* (Positive-Byte) (Geo) Geo)
  (lambda [n [g cobblestone]]
    (define width (geo-width g))
    (define gap (* width 0.75))
    (define square (geo-table n (make-list (* n n) g) 'cc 'cc gap gap))

    (cond [(< n 2) square]
          [else (let ([dsize (+ (* (- n 1) (+ width gap)) (* 0.2 gap))])
                  (geo-lt-superimpose (geo-anti-diagonal dsize dsize)
                                      square))])))

(define pythagorean-sequence : (-> (Pairof Integer (Listof Integer)) Geo)
  (lambda [ns]
    (define color (rgb* 'ForestGreen))
    (define extra-color (rgb* 'Crimson))
    (define unit 32.0)
    
    (define-values (arrows numbers)
      (for/fold ([arrows : (Listof Geo) null]
                 [numbers : (Listof Geo) (list (note-number (car ns) black))]
                 [prev : Integer (car ns)]
                 #:result (values (reverse arrows) (reverse numbers)))
                ([n (in-list (cdr ns))])
        (define arrow (note-arc-arrow (format "+~a" (- n prev)) (if (> n 10) extra-color color) unit))
        (define number (note-number n black))
        
        (values (cons (geo-inset arrow 4.0 0.0) arrows)
                (cons number numbers)
                n)))
    
    (geo-vc-append (geo-hc-append* #:gapsize (+ (font-size monofont) 0.4) arrows)
                   (geo-table (length ns) numbers 'cc 'cc unit))))

(define pythagorean-sequence-delta : (-> (Pairof Index (Listof Index)) (Listof Nonnegative-Real) (Listof Nonnegative-Real) (Listof Color) Geo)
  (lambda [ns units gapsizes lbl-colors]
    (define color grey)
    (define vunit (car units))
    
    (define arrows
      (for/fold ([arrows : (Listof Geo) null]
                 [prev : Index (car ns)]
                 #:result (reverse arrows))
                ([n (in-list (cdr ns))]
                 [unit (in-list units)]
                 [gapsize (in-list gapsizes)]
                 [lbl-color (in-list (cdr lbl-colors))])
        (define arrow (note-arc-arrow (format "+~a" (- n prev)) color unit lbl-color vunit 0.618))
        (define number (note-number n black))
        
        (values (cons (geo-inset arrow 12.0 0.0 12.0 gapsize) arrows)
                n)))
    
    (geo-vc-append (geo-hc-append* arrows))))

(define pythagorean-pyramid : (-> Positive-Byte Color Geo)
  (lambda [n c]
    (define prev (quotient (* n (sub1 n)) 2))
    (define curr (quotient (* n (add1 n)) 2))
    
    (geo-pyramid (build-list curr (λ [[i : Index]]
                                    (if (>= i prev) (geo-circle r #:stroke #false #:fill c) cobblestone)))
                 2.0 12.0)))

(define pythagorean-half-square : (->* (Positive-Byte Color) ((-> Integer Integer Boolean)) Geo)
  (lambda [n c [cmp <]]
    (geo-table* (build-list n (λ [[i : Index]]
                                (build-list n (λ [[j : Index]]
                                                (cond [(cmp (+ i 1) (- n j)) cobblestone]
                                                      [(= (+ i 1) (- n j)) (geo-circle r #:stroke #false #:fill c)]
                                                      [else #false])))))
                'cc 'cc 5.0 5.0)))

(define pythagorean-highlighted-square : (-> Positive-Byte Color Geo)
  (lambda [n c]
    (geo-table* (build-list n (λ [[i : Index]]
                                (build-list n (λ [[j : Index]]
                                                (if (= (+ i 1) (- n j)) (geo-circle r #:stroke #false #:fill c) cobblestone)))))
                'cc 'cc 5.0 5.0)))

(define pythagorean-compact-square : (-> Positive-Byte Nonnegative-Real Color Geo)
  (lambda [n r c]
    (geo-table* (build-list n (λ [[i : Index]]
                                (build-list n (λ [[j : Index]]
                                                (if (= (+ i 1) (- n j))
                                                    (geo-circle r #:stroke #false #:fill c)
                                                    (geo-circle r #:stroke #false #:fill black))))))
                'cc 'cc 0.0 0.0)))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
(define 2triangles->square : Geo
  (let* ([arrow (geo-arrow 16.0 45.0)]
         [color (rgb* 'ForestGreen)]
         [lhs (pythagorean-half-square 5 color <)]
         [rhs (pythagorean-half-square 5 color >)])
    (geo-hc-append #:gapsize 20.0
                    (pythagorean-pyramid 5 color)
                    arrow
                    lhs
                    arrow
                    (geo-lc-superimpose lhs (geo-inset rhs 0.0 6.0))
                    arrow
                    (geo-lc-superimpose lhs rhs))))

(define limit.dia : Geo
  (let ([color (rgb* 'DarkOrange)])
    (geo-hc-append #:gapsize 24.0
                   (pythagorean-compact-square  5 8 color)
                   (pythagorean-compact-square 10 4 color)
                   (pythagorean-compact-square 20 2 color)
                   (pythagorean-compact-square 40 1 color)
                   (pythagorean-compact-square 80 1/2 color)
                   (geo-text "......")
                   (let* ([ssize (* 5 8 2)]
                          [dsize (- ssize 0.0)])
                     (geo-cc-superimpose (geo-square ssize #:stroke (desc-stroke #:color black #:join 'round) #:fill black)
                                          (geo-anti-diagonal #:stroke (desc-stroke #:width 0.5 #:color color #:cap 'round)
                                                             dsize dsize))))))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
(define banner.dia : Geo
  (let* ([arrow (geo-arrow 16.0 45.0)]
         [color (rgb* 'ForestGreen)]
         [lhs (pythagorean-half-square 5 color <)]
         [rhs (pythagorean-half-square 5 color >)])
    (geo-hc-append #:gapsize 8.0
                    (geo-lc-superimpose lhs (geo-inset rhs 0.0 6.0))
                    arrow
                    (geo-lc-superimpose lhs rhs))))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
(module+ main
  (geo-frame (pythagorean-sequence (list 1 3 6 10 15 21 28 36)))

  (geo-hb-append* #:gapsize 16.0
                  (map pythagorean-pyramid (list 1 2 3 4 5 6) hl-colors))

  (geo-hb-append* #:gapsize 16.0
                  (map pythagorean-highlighted-square (list 1 2 3 4 5 6) hl-colors))
  
  (geo-vl-append #:gapsize 16.0
                 (pythagorean-square 1)
                 (pythagorean-square 2)
                 (pythagorean-square 4))

  2triangles->square
  limit.dia

  banner.dia)
