(defsystem "foundations-core"
  :version "0.1.0"
  :author "José E Moraes"
  :license "MIT"
  :description "Foundations Core: Information Theory Backend"
  :depends-on ("woo"
               "ningle"
               "com.inuoe.jzon"
               "alexandria"
               "serapeum"
               "lack-middleware-backtrace")
  :components ((:module "src"
                :components
                ((:file "main" :depends-on ("core" "api"))
                 (:module "core"
                  :components ((:file "entropy")))
                 (:module "api"
                  :depends-on ("core")
                  :components ((:file "routes"))))))
  :in-order-to ((test-op (test-op "foundations-core/tests"))))

(defsystem "foundations-core/tests"
  :author "José E Moraes"
  :license "MIT"
  :depends-on ("foundations-core"
               "fiveam")
  :components ((:module "tests"
                :components
                ((:file "main")
                 (:file "core-tests" :depends-on ("main")))))
  :perform (test-op (op c) (symbol-call :fiveam :run! :foundations-tests)))
