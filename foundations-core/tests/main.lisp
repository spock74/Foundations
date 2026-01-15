(defpackage :foundations.tests.main
  (:use :cl :fiveam)
  (:export #:run-tests
           #:foundations-tests))
(in-package :foundations.tests.main)

(def-suite :foundations-tests
  :description "Main test suite for Foundations Core")

(in-suite :foundations-tests)

;; This file primarily sets up the suite. 
;; Actual tests will be defined in other files but use this suite.
