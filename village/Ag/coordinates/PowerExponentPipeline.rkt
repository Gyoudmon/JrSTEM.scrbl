#lang typed/racket/base

(provide (all-defined-out))

(require geofun/vector)

(require plotfun/cartesian)
(require pltfun/procedure)

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
(define range-color (rgb* 'ForestGreen))
(define a 4)

(define exprfont (desc-font plot-preset-marker-font #:size 18.0))
(define textfont (desc-font exprfont #:family 'sans-serif))

(define (|(ln(a/x))| [a : Real]) : (Values (-> Real Number) (-> Real Real))
  (values (procedure-rename
           (λ [[x : Real]]
             (let ([lnx (log x)])
               (+ (* -1.0 lnx lnx)
                  (* a lnx))))
           (string->symbol (format "-lnx^2+~a lnx" a)))
          
          (procedure-rename
           (λ [[t : Real]]
             (+ (* -1.0 t t)
                (* a t)))
           (string->symbol (format "-x^2+~a x" a)))))

(define (|x^(ln(a/x))| [a : Real]) : (Values (-> Real Real) (-> Real Real))
  (define-values (_ ft) (|(ln(a/x))| (real-part (log a))))
  
  (values (procedure-rename
           (λ [[x : Real]] (real-part (expt x (log (/ a x)))))
           (string->symbol (format "x^(ln(~a/x))" a)))
          (λ [[x : Real]] (real-part (exp (ft x))))))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
(define 对数函数 : (-> Geo Geo)
  (lambda [x]
    (geo-text "R" textfont #:color range-color)))

(define 二次函数 : (-> Geo Geo)
  (lambda [x]
    (geo-hc-append #:gapsize 3.0
                   (geo-text "(-∞, " textfont #:color range-color)
                   (geo-hc-append #:gapsize 2.0
                                  (geo-text "q" exprfont #:color range-color)
                                  (geo-text "(" textfont #:color range-color)
                                  (geo-vc-append (let ([d (geo-hc-append #:gapsize 3.0
                                                                         (geo-text "ln" textfont #:color range-color)
                                                                         (geo-text "a" exprfont #:color range-color))])
                                                   (geo-vc-append d (geo-hline (geo-width d) 2.0 #:stroke range-color)))
                                                 (geo-text "2" textfont #:color range-color))
                                  (geo-text ")" textfont #:color range-color))
                   (geo-text "]" textfont #:color range-color))))

(define 指数函数 : (-> Geo Geo)
  (lambda [x]
    (geo-hc-append #:gapsize 2.0
                   (geo-text "(0, " textfont #:color range-color)
                   (geo-try-repaint .note-fe^2 #:font-color range-color)
                   (geo-text "]" textfont #:color range-color))))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
(define note-qx : (->* (Any) (Char) Geo)
  (lambda [a [var #\t]]
    (define ^2 (geo-scale (geo-text "2" textfont #:ink? #true) 7/10))
    (define  t (geo-scale (geo-text (string var) exprfont) 1.15))
    
    (geo-hc-append #:gapsize 2.0
                   (geo-text "-" textfont)
                   (geo-pin* 1.5 0.16 0.0 0.16 t ^2)
                   (geo-text "+" textfont)
                   (if (geo? a) a (geo-text a textfont))
                   t)))

(define note-qlnx : (-> Any Geo)
  (lambda [a]
    (define ln (geo-text "ln" textfont))
    (define ^2 (geo-scale (geo-text "2" textfont) 7/10))
    (define  x (geo-scale (geo-text "x" exprfont #:ink? #true) 1.01))
    
    (geo-hb-append #:gapsize 2.0
                   (geo-text "-" textfont)
                   (geo-pin* 1.0 0.825 0.0 1.0 (geo-pin* 1.0 0.0 0.0 0.25 ln ^2) x)
                   (geo-text "+" textfont)
                   (if (geo? a) a (geo-text a textfont))
                   .note-lnx)))

(define note-fx : (-> Geo Geo)
  (lambda [a]
    (geo-pin* 1.25 0.0 0.0 0.4
              (geo-text "x" exprfont)
              (geo-scale (geo-hc-append #:gapsize 2.0
                                        (geo-text "ln" textfont)
                                        (geo-vc-append a
                                                       (geo-hline 16.0 8.0 #:stroke 'ForestGreen)
                                                       (geo-text "x" exprfont #:ink? #true)))
                         0.618))))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
(define note-ex : (->* (Any) (Font) Geo)
  (lambda [x [efont textfont]]
    (geo-pin* 1.2 0.0 0.0 0.75
              (geo-text "e" exprfont #:ink? #true)
              (geo-scale (if (geo? x) x (geo-text x efont #:ink? #true)) 7/10))))

(define .note-fe^2 : Geo
  (geo-hc-append #:gapsize 2.0
                 (geo-text "f " exprfont)
                 (geo-hc-append #:gapsize 1.0
                                (geo-text "(" textfont)
                                (note-ex 2)
                                (geo-text ")" textfont))))

(define-values (.|e^ln(e^4/x)| .y=e^4)
  (let* ([e^4 (note-ex 4)])
    (values (geo-scale (note-fx e^4) 1.618)
            e^4)))

(define .note-lnx : Geo
  (let ([ln (geo-text "ln" textfont)]
        [x (geo-scale (geo-text "x" exprfont #:ink? #true) 1.01)])
    (geo-pin* 1.1 0.795 0.0 1.0 ln x)))

(define .note-qmax : Geo
  (geo-pin* 1.025 1.0 0.0 0.95
            (geo-text "q" exprfont)
            (geo-scale (geo-text "max" textfont) 4/7)))

(define qln.plot
  (plot-cartesian
   #:width 800.0
   #:y-range (cons -4 +5)
   #:x-ticks (plot-fixed-ticks -2 18 1)
   #:y-ticks (plot-real-ticks* #:minor-count 0)
   #:x-grid-style (make-plot-grid-style #:minor-count 0)
   (let*-values ([(zero) (geo-scale (geo-text "0" textfont) 4/7)]
                 [(tzero) (geo-pin* 1.025 1.0 0.0 0.95 (geo-text "t" exprfont) zero)]
                 [(flnx ft) (|(ln(a/x))| a)]
                 [(t0) (* a 1/2)]
                 [(x0) (exp t0)]
                 [(qmax) (ft (* a 1/2))])
     (list (function log #:label .note-lnx #:label-position 0.618 #:color 'Grey)
           (function flnx #:label (note-qlnx a) #:label-position 0.01)
           (function ft #:label (note-qx a) #:label-position 0.94)
           (f:= qmax #:label (plot-label .note-qmax #:pin-angle 0.0) #:label-position 1.0 #:dash 'long-dash)
           (lines (list (cons t0 0) (cons t0 qmax)) #:dash 'long-dash #:marker 'bullet #:id 't0)
           (lines (list (cons x0 0) (cons x0 qmax)) #:dash 'long-dash #:marker 'bullet #:id 'et0)
           (lines (list (cons x0 t0) (cons 0 t0)) #:dash 'long-dash #:marker 'bullet #:id 'xt0)
           (sticker #:color 'et0 #:offset +2i
                    (geo-hc-append #:gapsize 2.0
                                   (geo-text "(" textfont)
                                   (geo-pin* 1.5 0.0 0.0 0.25 (geo-text "e" exprfont) (geo-scale tzero 6/8))
                                   (geo-text ", " textfont)
                                   .note-qmax
                                   (geo-text ")" textfont))
                    (make-rectangular x0 qmax) 'cb)
           (sticker #:color 't0 #:offset +2i
                    (geo-hc-append #:gapsize 2.0
                                   (geo-text "(" textfont)
                                   tzero
                                   (geo-text ", " textfont)
                                   .note-qmax
                                   (geo-text ")" textfont))
                    (make-rectangular t0 qmax) 'cb)))))

(define detailed-qln.plot
  (plot-cartesian
   #:width 550.0
   #:y-range (cons -2 +2)
   #:x-ticks (plot-fixed-ticks* -1 4 1 1)
   #:y-ticks (plot-real-ticks* #:minor-count 1)
   #:x-grid-style (make-plot-grid-style #:minor-count 9)
   (let*-values ([(delta) (values 2/5)]
                 [(flnx ft) (|(ln(a/x))| a)]
                 [(qed) (λ [[x : Real]] : Real (ft (- x 1)))]
                 [(lft rgt) (values (qed (- 1 delta)) (qed (+ 1 delta)))])
     (list (function qed 0 (- 1 delta) #:label #false #:color 'DimGray #:dash 'short-dash #:id 'shadow)
           (function qed (+ 1 delta) 3 #:label "右移一单位" #:color 'shadow #:dash 'short-dash #:label-position 0.99 #:label-placement 'flip)
           (function flnx #:label (note-qlnx a) #:label-position 0.96)
           (function ft -1 2 #:label (note-qx a) #:label-position 0.97)
           (function qed (- 1 delta) (+ 1 delta) #:label #false #:color 'OrangeRed #:dash 'short-dash #:id 'hilighted)
           (lines (let ([xb (- 1 delta)]) (list (cons xb (- lft)) (cons xb lft))) #:dash 'long-dash #:marker 'bullet)
           (lines (let ([xb (+ 1 delta)]) (list (cons xb (- rgt)) (cons xb rgt))) #:dash 'long-dash #:marker 'bullet)))))

(define q+e.plot
  (plot-cartesian
   #:width 800.0
   #:x-ticks (plot-fixed-ticks* -4 64 4 0)
   #:y-ticks (plot-fixed-ticks* -4 16 4 0)
   #:x-grid-style (make-plot-grid-style #:minor-count 0)
   (let-values ([(flnx ft) (|(ln(a/x))| 4)])
     (list (f:kx+b 1 0 #:color 'DimGrey #:dash 'long-dash #:label-position 0.98)
           (function flnx #:label (note-qlnx 4) #:label-position 0.20)
           (function exp #:label (note-ex 'x exprfont) #:label-position 0.995)
           (function log #:label .note-lnx #:label-position 0.618 #:label-placement 'flip)))))

(define fx.plot
  (plot-cartesian
   #:width 500.0
   #:x-range (cons 0 80)
   #:y-range (cons 0 60)
   #:x-grid-style (make-plot-grid-style #:minor-count 3)
   (let*-values ([(fx _) (|x^(ln(a/x))| (exp a))]
                 [(x0) (exp 2)])
     (list (function fx #:label .|e^ln(e^4/x)| #:label-position 0.382)
           (f:= (fx x0) #:label (plot-label .y=e^4 #:pin-angle 0.0) #:label-position 1.00)
           (lines (list (cons x0 0) (cons x0 (fx x0))) #:dash 'long-dash #:marker 'bullet #:id 'peak)
           (sticker #:color 'peak #:offset +2i
                    (geo-hc-append #:gapsize 2.0
                                   (geo-text "(" textfont)
                                   (note-ex 2)
                                   (geo-text ", " textfont)
                                   .note-fe^2
                                   (geo-text ")" textfont))
                    (make-rectangular x0 (fx x0)) 'cb)))))

(define fqx.plot
  (plot-cartesian
   #:width 650.0
   #:x-ticks (plot-fixed-ticks* -2 20 2 1)
   #:y-ticks (plot-fixed-ticks* +0 10 2 1)
   #:x-grid-style (make-plot-grid-style #:minor-count 1)
   (let*-values ([(a) 3]
                 [(fx fqx) (|x^(ln(a/x))| (exp a))]
                 [(qmax) (fx (exp (/ a 2)))])
     (list (function fx #:label (geo-scale (note-fx (note-ex a)) 1.2) #:label-position 0.618)
           (function fqx 0 +inf.0 #:label (plot-label (note-ex (note-qx a #\x)) #:at (exp 1)) #:color 'Brown)
           (function fqx -inf.0 0 #:label (plot-label "定义域外" #:at -0.25 #:pin-angle -7pi/8 #:pin-length (&% 256)) #:color 'DimGrey #:dash 'short-dash)
           (f:= qmax #:label (plot-label .note-qmax #:pin-angle 0.0) #:label-position 1.0 #:dash 'long-dash)
           (points (list 0) #:color 'ForestGreen)))))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
(define composition.dia
  (geo-hc-append (geo-inset (geo-text "x" exprfont) 32.0 8.0 0.0 2.0)
                 ((inst plt-flow-functions Geo) #:grid-width (&: 1.28)
                                                (geo-text "(0, +∞)" textfont #:color range-color)
                                                对数函数 二次函数 指数函数)
                 (geo-inset (geo-hc-append #:gapsize 3.0
                                           (geo-text "f" exprfont)
                                           (geo-hc-append #:gapsize 1.0
                                                          (geo-text "(" textfont)
                                                          (geo-text "x" exprfont)
                                                          (geo-text ")" textfont)))
                            32.0 2.0 0.0 8.0)))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
(define banner.plot
  (geo-pin* 1.0 0.0 1.0 0.618
   (plot-cartesian #:width 300 #:height 128
                   #:x-ticks (plot-fixed-ticks* -2 18 4 0)
                   #:y-ticks (plot-fixed-ticks* -2 6 2 0)
                   #:x-grid-style (make-plot-grid-style #:minor-count 0)
                   (let*-values ([(note-qmax) (geo-pin* 1.025 1.0 0.0 0.95 (geo-text "q" exprfont) (geo-scale (geo-text "max" textfont) 4/7))]
                                 [(flnx ft) (|(ln(a/x))| a)]
                                 [(t0) (* a 1/2)]
                                 [(x0) (exp t0)]
                                 [(qmax) (ft (* a 1/2))])
                     (list (function flnx #:label (note-qlnx a) #:label-position 0.75)
                           (function ft #:label (note-qx a) #:label-position 0.85)
                           (f:= qmax #:label (plot-label note-qmax #:pin-angle 0.0) #:label-position 1.0 #:dash 'long-dash)
                           (points (list (cons t0 qmax) (cons x0 qmax))))))
   (geo-scale (geo-cc-superimpose (geo-path #:stroke (desc-stroke #:width 2.0 #:color 'RoyalBlue #:dash 'short-dash)
                                            #:target-tip 'arrow
                                            (list 0.0 340.0))
                                  (geo-hc-append #:gapsize 24.0
                                                 (geo-frame #:border #false #:background 'MediumAquamarine #:padding '(4.0 8.0)
                                                            (geo-text "对数函数" plot-preset-axis-desc-font))
                                                 (geo-frame #:border #false #:background 'Coral #:padding '(4.0 8.0)
                                                            (geo-text "二次函数" plot-preset-axis-desc-font))
                                                 (geo-frame #:border #false #:background 'SkyBlue #:padding '(4.0 8.0)
                                                            (geo-text "指数函数" plot-preset-axis-desc-font))))
              0.75)))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
(module+ main
  (geo-hc-append #:gapsize 4.0 qln.plot detailed-qln.plot)
  (geo-hc-append #:gapsize 4.0 q+e.plot fx.plot)

  fqx.plot
  
  composition.dia
  banner.plot)
