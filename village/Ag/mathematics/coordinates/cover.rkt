#lang typed/racket/base

(provide (all-defined-out))

(require geofun/vector)

(require "../../physics/hookes-law.rkt")
(require "../function.rkt")

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
(define junior-cover-image hookes-law-plot)
(define senior-cover-image white-cart)

;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;;
(module+ main
  junior-cover-image
  senior-cover-image)
