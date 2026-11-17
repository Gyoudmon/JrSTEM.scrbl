#lang racket/base

(provide (all-defined-out))
(provide (all-from-out "../../literacy/zh.rkt"))
(provide (all-from-out digimon/tamer))
(provide (rename-out [:rdr :desc]))

(require digimon/tamer)
(require digimon/collection)

(require (for-syntax syntax/parse))

(require "card.rkt")
(require "../../literacy/zh.rkt")

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
(define-syntax (article-desc stx)
  (syntax-parse stx #:datum-literals []
    [(_ (~alt (~optional (~seq #:max-width max-width) #:defaults ([max-width #'208]))
              (~optional (~seq #:literacy literacy (~optional nliteracy)) #:defaults ([literacy #'null] [nliteracy #'0]))
              (~optional (~seq #:concepts concepts (~optional nconcept)) #:defaults ([concepts #'null] [nconcept #'0]))
              (~optional (~seq #:methods methods (~optional nmethod)) #:defaults ([methods #'null] [nmethod #'0]))
              (~optional (~seq #:disciplines disciplines (~optional ndiscipline)) #:defaults ([disciplines #'null] [ndiscipline #'0]))
              (~optional (~seq #:grades grades) #:defaults ([grades #'#false]))
              (~optional (~seq #:save-as basename) #:defaults ([basename #'#false]))
              (~once (~seq #:title title))
              (~once (~seq #:timestamp date))
              (~once (~seq #:aha-moment aha-moment)))
        ...)
     (syntax/loc stx
       (handbook-sidenote*
        (handbook-word-count
         #:make-content (λ [asian letters emoji chars] (string-append (~integer (+ asian letters emoji)) " Words"))
         #:make-element (geo-problem-info #:max-width max-width #:save-as basename
                                          title aha-moment date
                                          grades
                                          (if (exact-positive-integer? ndiscipline) (cons disciplines ndiscipline) disciplines)
                                          (if (exact-positive-integer? nconcept) (cons concepts nconcept) concepts)
                                          (if (exact-positive-integer? nliteracy) (cons literacy nliteracy) literacy)
                                          (if (exact-positive-integer? nmethod) (cons methods nmethod) methods)))))]))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
(tamer-default-algorithm-label "算法")

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
(define problem-logo (stone-image "self/mini-icon@2x.png" #:scale 0.042))

(define note-problem-style (make-style "noteProblem" '(multicommand)))
(define note-problem+figure-style (make-style "noteProblemWithFigure" '(multicommand)))
(define note-critical-thinking-style (make-style "noteCriticalThinking" '(multicommand)))
(define note-proof-style (make-style "noteProof" '(multicommand)))
(define note-solution-style (make-style "noteSolution" '(multicommand)))
(define note-solution+figure-style (make-style "noteSolutionWithFigure" '(multicommand)))
(define note-complain-style (make-style "noteComplain" null))
(define note-bonus-style (make-style "noteBonus" null))
(define note-emph-style (make-style "noteEmph" null))
(define note-question-style (make-style "noteQuestion" null))

(define note-latex-anchor 'problem)
(define note-exercise-index-type 'note:problem)
(define note-solution-index-type 'note:solution)

(define note-problem
  (lambda [#:tag [maybe-tag #false] #:figure [figure #false] #:figure% [fw% 0.32] #:gap:ex [gap 4] . paras]
    (define tag (or maybe-tag (gensym 'exe:)))
    
    (make-tamer-indexed-traverse-block
     #:latex-anchor note-latex-anchor
     (λ [type chapter-index current-index]
       (values tag
               (list* (para (format "λ主线任务 ~a.~a" chapter-index current-index))
                      (nested (decode-flow paras))
                      (cond [(not figure) null]
                            [else (list (para figure)
                                        (para (number->string fw%))
                                        (para (number->string gap)))]))))
     note-exercise-index-type
     (if (not figure) note-problem-style note-problem+figure-style))))

(define note-solution
  (lambda [#:tag [maybe-tag #false] #:figure [figure #false] #:figure% [fw% 0.32] #:gap:ex [gap 4] . paras]
    (define tag (or maybe-tag (gensym 'sol:)))
    
    (make-tamer-indexed-traverse-block
     #:latex-anchor note-latex-anchor
     (λ [type chapter-index current-index]
       (values tag
               (list* (para (format "λ普通攻略 ~a.~a" chapter-index current-index))
                      (nested (apply tamer-indent-paragraphs paras))
                      (cond [(not figure) null]
                            [else (list (para figure)
                                        (para (number->string fw%))
                                        (para (number->string gap)))]))))
     note-solution-index-type
     (if (not figure) note-solution-style note-solution+figure-style))))

(define note-proof
  (lambda paras
    (make-nested-flow note-proof-style 
                      (list #;(para problem-logo)
                            (apply tamer-indent-paragraphs paras)))))

(define note-critical
  (lambda [question answer]
    (make-nested-flow note-critical-thinking-style 
                      (list (para problem-logo)
                            (para "批判性思维")
                            (apply tamer-indent-paragraphs question)
                            (apply tamer-indent-paragraphs answer)))))

(define note-bonus
  (lambda paras
    (make-nested-flow note-bonus-style 
                      (list (apply tamer-indent-paragraphs paras)))))

(define note-complain
  (lambda paras
    (make-nested-flow note-complain-style 
                      (list (apply tamer-indent-paragraphs paras)))))

(define note-tag
  (lambda [bcolor fgcolor content]
    (texbook-command "noteTag" #:opt-args (list bcolor) #:args (list fgcolor) content)))

(define note-choice-tag
  (lambda [color content]
    (texbook-command "noteChoiceTag" #:args (list color) content)))

(define (tag:pass body) (note-choice-tag 'Green (emph body)))
(define (tag:fail body) (note-choice-tag 'Red (emph body)))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
(define tag:grade (note-tag 'Chocolate 'Black (emph "小学高年级")))
(define tag:junior (note-tag 'Chocolate 'Black (emph "初中")))
(define tag:senior (note-tag 'Chocolate 'Black (emph "高中")))

(define tag:Aok (tag:pass (emph "A 选择正确")))
(define tag:Bok (tag:pass (emph "B 选择正确")))
(define tag:Cok (tag:pass (emph "C 选择正确")))
(define tag:Dok (tag:pass (emph "D 选择正确")))

(define tag:Abad (tag:fail (emph "A 选择错误")))
(define tag:Bbad (tag:fail (emph "B 选择错误")))
(define tag:Cbad (tag:fail (emph "C 选择错误")))
(define tag:Dbad (tag:fail (emph "D 选择错误")))
