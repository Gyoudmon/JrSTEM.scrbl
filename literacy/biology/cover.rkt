#lang typed/racket/base

(provide (all-defined-out))

(require "terminalia-molinetii/plant.rkt")

(require geofun/vector)

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
(define cover-image (the-tree*! #:order 16 (make-renamon #:stroke track-pen #:angle pi/7 100)))

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
(module+ main
  cover-image
  (geo-flsize cover-image))
