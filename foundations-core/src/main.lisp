(defpackage :foundations
  (:use :cl)
  (:import-from :woo
                #:run)
  (:import-from :foundations.api.routes
                #:*app*)
  (:import-from :lack.middleware.backtrace
                #:*lack-middleware-backtrace*)
  (:import-from :lack.component
                #:to-app)
  (:export #:start
           #:stop))
(in-package :foundations)

(defvar *server* nil)

(defun start (&key (port 5000) (address "127.0.0.1"))
  (when *server*
    (format t "Server is already running.~%")
    (return-from start))
  
  (format t "Starting Foundations Core server on ~A:~A...~%" address port)
  (setf *server* 
        (woo:run 
         (funcall lack.middleware.backtrace:*lack-middleware-backtrace*
                  (to-app *app*))
         :port port
         :address address
         :debug t)))

(defun stop ()
  (when *server*
    (woo:stop *server*)
    (setf *server* nil)
    (format t "Server stopped.~%")))
