#lang typed/racket/base

(provide (all-defined-out))

(require racket/list)
(require geofun/vector)

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
(define note-crop : (-> Nonnegative-Real Geo)
  (lambda [r]
    (geo-circle r)))

(define note-partner : (-> Nonnegative-Real Geo)
  (lambda [r]
    (geo-circle r #:fill black)))

(define note-column : (-> Nonnegative-Real Integer Boolean Geo)
  (lambda [r i show-hint?]
    (define crop (note-crop r))
    (define subgroup
      (geo-vc-append #:gapsize r
                     crop
                     (cond [(even? i) crop]
                           [else (note-partner r)])))

    (cond [(not show-hint?) subgroup]
          [else (geo-frame #:border (desc-stroke #:dash 'long-dash #:color 'FireBrick)
                           #:padding 4.0
                           subgroup)])))

(define note-crops : (->* () (Positive-Fixnum Boolean) Geo)
  (lambda [[n 1] [show-hint? #false]]
    (define r : Nonnegative-Real 10)
    (define crop (note-crop r))
    (define partner (note-partner r))
    (define 2crops (geo-vc-append #:gapsize r crop crop))
    (define crop+partner (geo-vc-append #:gapsize r crop partner))

    (geo-hc-append* #:gapsize r
                    (build-list n (λ [[i : Index]]
                                    (cond [(even? i) 2crops]
                                          [else crop+partner]))))))

(define note-groupped-crops : (->* () (Positive-Fixnum) Geo)
  (lambda [[n 1]]
    (define group
      (geo-frame #:border (desc-stroke #:dash 'long-dash #:color 'DodgerBlue)
                 #:padding 3.0
                 (note-crops 2)))

    (define-values (q r) (quotient/remainder n 2))

    (geo-hc-append* #:gapsize 8.0
                    (let ([grps (make-list q group)])
                      (cond [(zero? r) grps]
                            [else (append grps (list (note-crops 1)))])))))

(define note-crop-chain : (->* () (Positive-Index #:hide-label? Boolean) Geo)
  (lambda [[n 1] #:hide-label? [hide-label? #false]]
    (define arrow : Geo (geo-arrow 4.0 24.0 #:fill black #:stroke #false))
    (define dot : Geo (geo-circle 2 #:fill black #:stroke #false))

    (define chain
      (append (add-between (build-list n (λ [[i : Index]] (note-crops (add1 i))))
                           arrow)
              (list arrow
                    (geo-hc-append #:gapsize 8.0
                                   dot dot dot))))

    (define labels
      (for/list : (Listof (Option Geo)) ([i (in-naturals 1)]
                                         [g (in-list (cdr chain))])
        (and (eq? g arrow)
             (geo-text (format "(~a)" (add1 (quotient i 2)))))))

    (if (not hide-label?)
        (geo-table* (list chain labels) 'cc 'cc 8.0 8.0)
        (geo-hc-append* #:gapsize 8.0 chain))))

(define note-crop-vchain : (->* () (Positive-Index) Geo)
  (lambda [[n 1]]
    (geo-hc-append #:gapsize 16.0
                   (geo-arrow 4.0 (* (* n 4) 16.0) pi/2 #:fill black #:stroke #false)
                   (geo-vl-append* #:gapsize 8.0
                                   (build-list n (λ [[i : Index]] (geo-frame #:border (desc-stroke #:dash 'long-dash #:color 'DimGrey)
                                                                             #:padding 3.0
                                                                             (note-groupped-crops (add1 i)))))))))

(define note-real-crop-field : (->* () (Positive-Index Positive-Index) Geo)
  (lambda [[n 1] [c 3]]
    (define radius 16)
    (define-values (gn r) (quotient/remainder n c))
    (define crop (note-crop radius))
    (define partner (note-partner radius))
    
    (geo-table c
               (append (build-list gn (λ [[i : Index]]
                                        (geo-frame #:border (desc-stroke #:dash 'long-dash #:color 'ForestGreen)
                                                   #:padding 3.0
                                                   (geo-table c
                                                              (list-set (make-list 9 crop)
                                                                        (random 9)
                                                                        partner)
                                                              'cc 'cc 8.0 8.0))))
                       (list (geo-table r (make-list (* r 3) crop)
                                        'cc 'cc 8.0 8.0)))
               'lc 'lc 16.0 16.0)))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
(define crop-chain : Geo (note-crop-chain 5))
(define plain-crops : Geo (note-crop-vchain 5))

(define banner.dia (note-real-crop-field 17))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
(module+ main
  crop-chain
  plain-crops
  banner.dia)
