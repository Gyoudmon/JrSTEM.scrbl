#lang typed/racket/base

(provide (all-defined-out))

(require racket/list)
(require geofun/vector)

(require geofun/village/avatar/bacteriophage)
(require pltfun/procedure)

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
(define geo-symbol : (->* (Char Font) (Flonum) Geo)
  (lambda [sym font [L 1.0]]
    (define color (hsv (random 360) 1.0 L))

    (bacteriophage-logo #:sheath-length 0.0 #:symbol sym #:fill-alpha 0.42
                        #:λ-color color #:border-color color #:edge-color color
                        #:fibre-color color #:left-foot-border-color color #:right-foot-border-color color
                        (* (font-size font) 0.618))))

(define geo-interdisciplinary-screen : (->* () ((Option (-> Nonnegative-Flonum Geo)) Geo-Pin-Operator) Geo)
  (lambda [[banner #false] [op 'xor]]
    (parameterize ([default-procedure-body-fill (rgb* 'GhostWhite 0.92)])
      (define symfont (desc-font (default-art-font) #:family 'math))
      (define em : Nonnegative-Flonum (font-metrics-ref symfont 'em))
      (define bacteriophage (bacteriophage-logo 16.0 #:tail.deg 24.0 #:fill-alpha 0.8 #;#;#:sheath-length 0.0))
      (define stick : Geo (geo-rounded-rectangle (* em 1.618) (* em 0.382) #:fill 'GhostWhite #:stroke #false))
      (define characters (list #\Σ #\Ψ #\∃ #\∀ #\Γ #\→ #\∆ #\∞ #\⊗ #\⋀))
      (define symbols : (Listof Geo)
        (for/list ([sym (in-list characters)])
          (geo-scale (geo-rotate (geo-symbol sym symfont) (* (random) 2pi))
                     (+ 0.30 (* (random) 0.7)))))
      
      (define bacterium
        (plt-procedure #:iofill (λ [idx var type] (rgb* 'GhostWhite 1/phi)) #:io-width (- (geo-width stick) 1.0)
                       #:corner-radius (&% 50)
                       #:border (desc-stroke (default-procedure-border) #:color 'SlateGray #:width 4.0)
                       (λ [[rem : Nonnegative-Flonum]] : Geo
                         (geo-cc-superimpose (geo-blank (* rem 8.0) (* rem 3.0))
                                             (if (not banner) (geo-blank) (banner rem))))
                       #() #false))

      (geo-vc-append #:gapsize (- em)
                     (geo-cb-superimpose #:operator 'atop
                                         (geo-pin* #:operator op
                                                   0.5 0.75 0.12 0.0
                                                   (geo-rotate bacteriophage -18.0 'deg)
                                                   bacterium)
                                         stick)
                     (geo-pyramid (shuffle symbols) (* em -0.5) (* em 0.5) '??)))))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
(define splash (geo-interdisciplinary-screen))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
(module+ main
  splash)
