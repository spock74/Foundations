(defpackage :foundations.core.entropy
  (:use :cl)
  (:export #:calculate-shannon-entropy
           #:calculate-markov-entropy
           #:calculate-kl-divergence))
(in-package :foundations.core.entropy)

(declaim (optimize (speed 3) (safety 1) (debug 0)))

(defun calculate-shannon-entropy (text)
  "Calculates the Shannon entropy of the given TEXT string in bits.
   H(X) = - sum(p(x) * log2(p(x)))"
  (declare (type string text))
  (let* ((len (length text))
         (counts (make-hash-table :test 'eql :size 256)) ;; Assuming ASCII/extended ASCII for speed, but eql works for chars too
         (entropy 0.0d0))
    (declare (type fixnum len)
             (type double-float entropy))
    
    (if (zerop len)
        (return-from calculate-shannon-entropy 0.0d0))

    ;; Count frequencies
    (loop for char across text do
      (incf (gethash char counts 0)))

    ;; Calculate entropy
    (maphash (lambda (char count)
               (declare (ignore char) (type fixnum count))
               (let ((prob (/ (float count 0.0d0) (float len 0.0d0))))
                 (unless (zerop prob)
                   (decf entropy (* prob (log prob 2.0d0))))))
             counts)
    entropy))

(defun calculate-markov-entropy (text order)
  "Calculates the Markov conditional entropy of order ORDER for TEXT.
   Returns a plist with :entropy (float) and :matrix (hash-table of transitions)."
  (declare (type string text)
           (type fixnum order))
  
  (let ((len (length text)))
    (declare (type fixnum len))
    
    (if (<= len order)
        (return-from calculate-markov-entropy 
          (list :entropy 0.0d0 :transition-matrix (make-hash-table))))

    (let ((transitions (make-hash-table :test 'equal :size len))
          (contexts (make-hash-table :test 'equal :size len))
          (total-transitions (- len order))
          (entropy 0.0d0))
      
      ;; Build transition counts
      ;; Context is substring of length order
      ;; Target is the next character
      (loop for i from 0 below total-transitions
            for context = (subseq text i (+ i order))
            for next-char = (char text (+ i order))
            do
            (incf (gethash context contexts 0))
            
            (let ((next-chars-map (gethash context transitions)))
              (unless next-chars-map
                (setf next-chars-map (make-hash-table :test 'eql))
                (setf (gethash context transitions) next-chars-map))
              (incf (gethash next-char next-chars-map 0))))

      ;; Calculate conditional entropy
      ;; H(Y|X) = - sum(P(x) * sum(P(y|x) * log2(P(y|x))))
      (maphash (lambda (context next-chars-map)
                 (let* ((ctx-count (gethash context contexts))
                        (p-ctx (/ (float ctx-count 0.0d0) (float total-transitions 0.0d0)))
                        (local-entropy 0.0d0))
                   (declare (type fixnum ctx-count)
                            (type double-float p-ctx))
                   
                   (maphash (lambda (next-char count)
                              (declare (ignore next-char) (type fixnum count))
                              (let ((p-cond (/ (float count 0.0d0) (float ctx-count 0.0d0))))
                                (unless (zerop p-cond)
                                  (decf local-entropy (* p-cond (log p-cond 2.0d0))))))
                            next-chars-map)
                   
                   (incf entropy (* p-ctx local-entropy))))
               transitions)

      (list :entropy entropy
            :transition-matrix transitions))))

(defun calculate-kl-divergence (text-p text-q)
  "Calculates the Kullback-Leibler Divergence D(P || Q) between two texts.
   Uses Laplace smoothing to avoid division by zero."
  (declare (type string text-p text-q))
  
  (let ((counts-p (make-hash-table :test 'eql))
        (counts-q (make-hash-table :test 'eql))
        (vocab (make-hash-table :test 'eql))
        (len-p (length text-p))
        (len-q (length text-q)))
    (declare (type fixnum len-p len-q))
    
    ;; 1. Build Histograms and Unified Vocabulary
    (loop for char across text-p do 
          (incf (gethash char counts-p 0))
          (setf (gethash char vocab) t))
    (loop for char across text-q do 
          (incf (gethash char counts-q 0))
          (setf (gethash char vocab) t))
    
    (let ((vocab-size (hash-table-count vocab))
          (divergence 0.0d0)
          ;; Smoothing parameter (alpha = 1 for simple Laplace)
          (alpha 1.0d0))
      
      ;; 2. Calculate KL Divergence iterating over unified vocabulary
      (maphash (lambda (char ignored)
                 (declare (ignore ignored))
                 (let* ((count-p (gethash char counts-p 0))
                        (count-q (gethash char counts-q 0))
                        
                        ;; Smoothed Probabilities: (count + alpha) / (Total + alpha * VocabSize)
                        ;; This ensures prob > 0 always.
                        (prob-p (/ (+ (float count-p 0.0d0) alpha)
                                   (+ (float len-p 0.0d0) (* alpha vocab-size))))
                        (prob-q (/ (+ (float count-q 0.0d0) alpha)
                                   (+ (float len-q 0.0d0) (* alpha vocab-size)))))
                   
                   ;; D_KL = sum P(x) * log2(P(x) / Q(x))
                   (incf divergence (* prob-p (log (/ prob-p prob-q) 2.0d0)))))
               vocab)
      divergence)))
