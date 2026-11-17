#lang typed/racket/base

(provide (all-defined-out))

(require geofun/vector)
(require geofun/markup)

(require racket/list)

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
(define make-growth-arrow : (-> Color Geo:Arrow)
  (lambda [c]
    (geo-arrow #:stroke c #:fill (desc-brush #:color c #:opacity 0.75)
               4.0 0.0)))

(define make-growth-terminator : (-> Color Geo:Circle)
  (lambda [c]
    (geo-circle #:stroke c #:fill (desc-brush #:color c #:opacity 0.50)
                #:diameters (list pi/4 3pi/4)
                3.0)))

(define make-spore : (-> Color (U Geo:Ellipse Geo))
  (lambda [c]
    (geo-scale (geo-bullet #:stroke c #:fill (desc-brush #:color c #:opacity 0.75)
                           10.0 2.5)
               -1.0 1.0)))

(define make-rhizoid : (-> Color (U Geo:Ellipse Geo))
  (lambda [c]
    (define unit
      (geo-ellipse #:stroke (desc-stroke #:color c #:width 1.0)
                   #:fill (desc-brush #:color c #:opacity 0.75)
                   5.0 2.0))
    (geo-hc-append unit unit)))

(define make-branch : (case-> [Renamon Real Real Float-Complex Float-Complex -> Geo]
                              [Color (Option Color) -> (-> Renamon Float-Complex Float-Complex Geo)])
  (case-lambda
    [(self length thickness start end)
     (let ([size (magnitude (- end start))]
           [the-trunk (desc-stroke trunk-pen #:width thickness #:cap 'round #:opacity (min 1.0 (* thickness 0.25)))]
           [the-track (desc-stroke #:width (~clamp thickness 0.75 1.50)
                                   #:dash (if (> thickness 2.0) 'long-dash 'solid)
                                   track-pen)])
       (geo-cc-superimpose
        (geo-hline size 1 #:stroke the-trunk)
        (geo-hline size 1 #:stroke the-track)))]
    [(halo-color pen-color)
     (λ [self start end]
       (let ([size (magnitude (- end start))]
             [the-trunk (desc-stroke trunk-pen #:width 8.0 #:color halo-color)]
             [the-track (desc-stroke track-pen #:width 1.5 #:color pen-color #:dash 'long-dash)])
         (geo-cc-superimpose
          (geo-hline size 1 #:stroke the-trunk)
          (geo-hline size 1 #:stroke the-track))))]))

(define trunk-color : FlRGBA (rgb* 'YellowGreen 0.32))
(define halo-color : FlRGBA (rgb* 'Lime 0.16))
(define trunk-pen : Pen (desc-stroke #:color trunk-color #:cap 'round))
(define track-pen : Pen (desc-stroke #:color 'ForestGreen #:width 0))
(define higher-axial-pen : Pen (desc-stroke #:color 'OliveDrab #:width 1.5))
(define higher-trunk-pen : Halo-Pen (desc-halo-stroke #:colors trunk-color #:width 10.0 #:scalable? #true))
(define lower-axial-pen : Pen (desc-stroke #:color 'SeaGreen #:width 1.0 #:dash 'short-dash))
(define lower-trunk-pen : Halo-Pen (desc-halo-stroke #:width 5.0 #:opacity 0.42 #:scalable? #true
                                                     #:colors (make-list 3 'OliveDrab)))

(define internode (make-growth-arrow 'Peru))
(define apex (make-growth-arrow 'ForestGreen))
(define spore (make-spore 'Goldenrod))
(define rhizoid (make-rhizoid 'DarkKhaki))
(define aborted (make-growth-terminator 'Crimson))

(define diafont (desc-font #:family 'math #:size 16))
(define small-font (desc-font #:family 'math #:size 12))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
(define-renamon-rule! W #:= W W - [=> - W + W + W] + [=> + W - W - W] #:- F)
(define-renamon-generator! woody-plant #:angle pi/6 #:desc "神似木本植物" #:- F F W)

(define-renamon-rule! T #:= D + [=> [=> - T] T] - D [=> - D T] + T #:- F)
(define-renamon-rule! D #:= D D #:- F)
(define-renamon-generator! herbaceous-plant #:angle (~rad 25 'deg) #:desc "神似草本植物" #:- - T)

(define-renamon-rule! S #:= D [=> + S] [=> - S] D S #:- F)
(define-renamon-generator! standard-tree #:order 7 #:angle (~rad 25.7 'deg) #:- S)

(define the-woody-plant (woody-plant*! (make-renamon 4 pi/2 #:stroke 'OliveDrab #:halo-stroke #false) #:order 4))
(define the-herbaceous-plant (herbaceous-plant*! (make-renamon 1.56 pi/2 #:stroke 'Goldenrod #:halo-stroke #false) #:order 6))
(define the-standard-tree/60 (standard-tree*! (make-renamon 1.36 #:stroke 'ForestGreen) #:angle pi/3 #:desc "计算机生成模型"))
(define the-standard-tree/30 (standard-tree*! (make-renamon 1.36 #:stroke 'ForestGreen) #:angle pi/6 #:desc "计算机生成模型"))

(define the-standard-tree/80 (standard-tree*! (make-renamon 1.36 #:stroke 'ForestGreen) #:angle (~rad 80.0 'deg) #:desc "无随机"))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
(define θ : (-> Flonum)
  (lambda []
    (* (real->double-flonum (random 75 115)) 0.01)))

(define Nθ : (-> Flonum)
  (lambda []
    (* (real->double-flonum (random 50 85)) 0.01)))

(define-renamon-rule! G #:with ([length : Real] [thickness : Real])
  #:= (let ([t-- (/ thickness (sqrt 2.0))])
        [~> [100 #:= (let ([l-- (* length 0.8)])
                       [=> (+ (θ)) (R l-- t--)] (- (θ)) (F l-- ~)
                       [=> (- (θ)) (R l-- t--)] (+ (θ)) (R l-- t--))]
            [100 #:= (let ([l-- (* length 0.7)])
                       [=> (+ (θ)) (R l-- t--)] (R l-- t--))]
            [100 #:= (let ([l-- (* length 0.7)])
                       [=> (- (θ)) (R l-- t--)] (R l-- t--))]]))

(define-renamon-rule! NG #:with ([length : Real] [thickness : Real])
  #:= (let ([t-- (/ thickness (sqrt 2.0))])
        [~> [100 #:= (let ([l-- (* length 0.8)])
                       [=> (+ (Nθ)) (R l-- t--)] (- (Nθ)) (F l-- ~)
                       [=> (- (Nθ)) (R l-- t--)] (+ (Nθ)) (R l-- t--))]
            [100 #:= (let ([l-- (* length 0.7)])
                       [=> (+ (Nθ)) (R l-- t--)] (R l-- t--))]
            [100 #:= (let ([l-- (* length 0.7)])
                       [=> (- (Nθ)) (R l-- t--)] (R l-- t--))]]))

(define-renamon-rule! R #:with ([length : Real] [thickness : Real])
  #:make-ribbon make-branch
  [(>= thickness 9.00) #:= (F length ~) (NG length thickness)]
  [(>= thickness 4.00) #:= (F length ~) (NG length thickness)]
  [(>= length 0.05) #:= (F length ~) (G length thickness)]
  #:- (F length ~))

(define-renamon-generator! the-tree #:with [[length : Real 1.0] [thickness : Real 10.0]] #:-
  (stamp (make-growth-arrow 'OliveDrab))
  (F length ~ (R::make-branch length thickness))
  (R length thickness))

(define the-abnorm-tree (the-tree*! #:order 10 (make-renamon 50 #:stroke track-pen #:angle pi/8 #:desc "计算机生成模型")))
(define the-normal-tree (the-tree*! #:order 10 (make-renamon 50 #:stroke track-pen #:angle pi/5 #:desc "计算机生成模型")))
(define the-amazing-tree (the-tree*! #:order 6 (make-renamon 50 #:stroke track-pen #:angle pi/3 #:desc "计算机生成模型")))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
(define sL^1 : Nonnegative-Flonum 0.72)
(define sL^2 : Nonnegative-Flonum (* sL^1 sL^1))
(define apex-branch (make-branch halo-color #false))

(define diagram-anchor->sticker : Geo-Track-Anchor->Sticker
  (lambda [anchor pos Width Height]
    (define-values (content font)
      (let ([desc (geo-anchor->string anchor)])
        (cond [(= (string-length desc) 1)
               (values (string->bytes/utf-8 desc) diafont)]
              [(> (string-length desc) 1)
               (let ([head (string-ref desc 0)])
                 (if (char-upper-case? head)
                     (values (<span> null (string head) (<sub> (substring desc 1))) diafont)
                     (values (<span> null (string (char-upcase head)) (<sub> (substring desc 1))) small-font)))]
              [else (values #"" diafont)])))
    
    (define body
      (if (symbol? anchor)
          (geo-markup content font #:color 'DimGrey)
          (geo-markup content font #:color 'RoyalBlue)))

    (case anchor
      [(A D #:E) (make-geo-sticker body 'lc +8.0)]
      [(J H B11 #:B12) (make-geo-sticker body 'lb 2.0-2.0i)]
      [(B1 B2 #:B3 C1 #:C2 #:pa #:pb #:p1 #:p2) (make-geo-sticker body 'ct +6.0i)]
      [(P) (make-geo-sticker body 'rt -8.0+2.0i)]
      [(B C M) (make-geo-sticker body 'lt +8.0-4.0i)]
      [(#:h1 #:h2 #:h3 S #:s2 #:s4) (make-geo-sticker body 'ct +4.0i)]
      [(N #:s1 #:s3) (make-geo-sticker body 'cb -4.0i)])))

(define new-higher-branching-renamon : (->* () (Positive-Real #:desc (Option String)) Renamon)
  (lambda [[stepsize 100] #:desc [desc #false]]
    (make-renamon #:make-avatar internode #:angle pi/4 #:desc desc
                  #:stroke higher-axial-pen #:halo-stroke higher-trunk-pen
                  #:anchor 'A
                  stepsize pi/2)))

(define-renamon-generator! monopodial-branching #:-
  (F 0.9 'B @)
  [=> (+ 1.5) (F sL^1 'B1 @)
      [=> (F (* sL^1 0.9) 'B2 @)
          [=> (f (* sL^1 0.81) '#:B3 #:~ apex-branch #:@ apex)]
          [=> (- 1.25) (f (* sL^2 0.9) #:~ apex-branch #:@ apex)]]
      [=> (- 1.25) (F sL^2 'B11 @)
          [=> + (f (* sL^2 0.9) #:~ apex-branch #:@ apex)]
          [=> (f (* sL^2 0.9) '#:B12 #:~ apex-branch #:@ apex)]]
      [=> + (f sL^2 #:~ apex-branch #:@ apex)]]
  
  (F 1 'C @)
  [=> (- 1.5) (F sL^1 'C1 @)
      [=> (f (* sL^1 0.9) '#:C2 #:~ apex-branch #:@ apex)]
      [=> + (f sL^2 #:~ apex-branch #:@ apex)]]
  
  (F 0.81 'D @)
  [=> (f 0.6561 '#:E #:~ apex-branch #:@ apex)]
  [=> (+ 1.0) (f (* sL^1 0.81) #:~ apex-branch #:@ apex)])

(define-renamon-generator! sympodial-branching #:-
  (F 0.6 'B)
  [=> (+ 0.5 @) (drift 0.6+0.15i (list 0.3) 'H)
      [=> (+ 0.6 @) (F 0.3 '#:h1)
          [=> (+ 0.6 @) (F 0.27 '#:h2)
              [=> (+ 0.6 @) (f 0.24 '#:h3 #:~ apex-branch #:@ apex)]
              [=> (F 0.1 #:@ aborted)]]
          [=> (F 0.1 #:@ aborted)]]
      (F 0.1 @ aborted)]
  
  (F 0.2 'C)
  [=> (- @)
      (F 0.5 'M)
      [=> (+ 1.5 @) (drift 0.6-0.15i (list 0.3) 'P)
          [=> (+ @) (F 0.5 '#:pa #:@) (f 0.45 '#:pb #:~ apex-branch #:@ apex)]
          [=> (- @) (F 0.4 '#:p1 #:@) (f 0.38 '#:p2 #:~ apex-branch #:@ apex)]
          (F 0.1 @ aborted)]
      
      (F 0.2 'N)
      [=> (- @) (drift 0.6+0.15i (list 0.3) 'S)
          [=> (- @) (F 0.3 '#:s1)
              [=> (+ @) (F 0.3 '#:s2)
                  [=> (- @) (F 0.3 '#:s3)
                      [=> (+ @) (f 0.3 '#:s4 #:~ apex-branch #:@ apex)]
                      (F 0.1 @ aborted)]
                  (F 0.1 @ aborted)]
              (F 0.1 @ aborted)]
          (F 0.1 @ aborted)]
      (F 0.2) (stick aborted)]
  (F 0.2 @ aborted))
    
(define make-true-dichotomous-branching : (->* () (Positive-Real) Renamon)
  (lambda [[stepsize 100]]
    (define-renamon! true-dichotomous-branching [#:make-avatar apex #:angle pi/4 #:desc "二歧分枝"
                                                 #:stroke lower-axial-pen #:halo-stroke lower-trunk-pen
                                                 #:anchor 'o
                                                 stepsize pi/3] #:-
      (drift 0.25-0.10i (list 0.125))
      [=> (drift 0.50-0.20i (list 0.20))
          [=> (drift 1.0-0.20i (list 0.9-0.30i) 'r2)
              (stick rhizoid 'rt -0.03i) ; the 2nd
              (drift 0.6+0.35i (list 0.1))
              [=> (drift 0.50+0.18i (list 0.30+0.15i 0.40+0.15i))
                  [=> (drift 1.0+0.20i (list 0.30+0.20i) #:@ spore)]
                  [=> (drift 1.0-0.10i (list 0.30-0.25i) #:@ spore)]]
              [=> (drift 0.50-0.25i (list 0.30-0.25i) 'r #:@)]]
          [=> (drift 1.5-0.10i (list 1.40-0.15i) 'r3)
              (stick rhizoid 'ct -0.005-0.02i) ; the 3rd
              (drift 0.5+0.50i (list 0.15) 's #:@)]]
      [=> - (drift 0.75-0.15i (list 0.2+0.15i 0.65-0.20i) 'r1)
          (stick rhizoid 'ct -0.015i) ; the 1st
          (drift 0.35+0.4i (list 0.10))
          [=> (drift 0.75+0.15i (list 0.5))
              [=> (drift 0.50+0.15i (list 0.30+0.15i))
                  [=> (drift 0.40+0.05i (list 0.20+0.05i) #:@ spore)]
                  [=> (drift 0.40-0.10i (list 0.20-0.10i) #:@ spore)]]
              [=> (drift 0.50-0.15i (list 0.30-0.15i))
                  [=> (drift 0.40+0.05i (list 0.20+0.05i) #:@ spore)]
                  [=> (drift 0.40-0.10i (list 0.20-0.10i) #:@ spore)]]]
          [=> (drift 0.50-0.25i (list 0.4))
              (drift 1.00-0.50i (list 0.20))
              (drift 0.15+0.05i (list 0.10) 'r4)
              (stick rhizoid 'rt -0.02i #| the 4th |#)
              (F 0.05 't #:@)]])

    true-dichotomous-branching))
    
(define the-monopodial-branching  (monopodial-branching*! (new-higher-branching-renamon #:desc "单轴分枝") #:anchor->sticker diagram-anchor->sticker))
(define the-sympodial-branching   (sympodial-branching*! (new-higher-branching-renamon #:desc "合轴分枝") #:anchor->sticker diagram-anchor->sticker))
(define the-dichotomous-branching (geo-track-stick (make-true-dichotomous-branching) diagram-anchor->sticker))

(define banner.dia
  (geo-hb-append #:gapsize -4.0
                 (geo-track-stick (make-true-dichotomous-branching 42) void)
                 (monopodial-branching*! (new-higher-branching-renamon 64))
                 (sympodial-branching*! (new-higher-branching-renamon 50))))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
(module+ main
  (geo-hb-append the-woody-plant the-herbaceous-plant #:gapsize 4.0)
  
  (geo-hb-append #:gapsize 16.0
                 (geo-frame the-standard-tree/30)
                 (geo-frame the-monopodial-branching)
                 (geo-frame the-sympodial-branching))

  (geo-frame the-dichotomous-branching)

  (geo-hb-append #:gapsize 16.0
                 the-abnorm-tree
                 the-normal-tree
                 the-amazing-tree)

  the-standard-tree/80
  banner.dia)
