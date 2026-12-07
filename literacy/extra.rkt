#lang racket/base

(provide (all-defined-out))
(provide (all-from-out digimon/tamer))
(provide (rename-out [:rdr :desc]))

(require digimon/tamer)
(require geofun/resize)
(require geofun/digitama/dc/raster)
(require psd/bitmap)

(require scribble/manual)

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
(define stone-image
  (lambda [path #:scale [scale 1.0]]
    (image #:scale (real->double-flonum scale)
           (digimon-path 'stone path))))

(define psd-image
  (lambda [path #:scale [scale 1.0]]
    (define path.psd (digimon-path 'literacy path))

    (elem #:style (make-style #false (list path.psd))
          (geo-scale (geo-bitmap (read-psd-bitmap path.psd)) scale))))

(define geo-vector
  (lambda [g [max-width 800] [max-height 0]]
    (geo-dsfit g max-width max-height)))

(define geo-margin-vector
  (lambda [g [max-width 216] [max-height 0]]
    (geo-dsfit g max-width max-height)))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
(define idea
  (lambda argv
    (apply racketoutput argv)))

(define focus
  (lambda argv
    (apply racketvalfont argv)))

(define question
  (lambda argv
    (apply racketparenfont argv)))

(define mlink
  (lambda argv
    (apply litchar argv)))

(define hotkeys
  (lambda keys
    (elem #:style "keys"
          (string-join (add-between (map ~a keys) "+")))))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
(define japanese
  (lambda [#:latex? [latex? 'auto] . contents]
    (cond [(symbol? latex?)
           (make-traverse-element
            (λ [get set!]
              (japanese #:latex? (handbook-latex-renderer? get)
                       contents)))]
          [(and latex?) (make-element "japanese" (list contents))]
          [else contents])))
