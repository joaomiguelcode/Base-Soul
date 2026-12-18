import { observe } from "@/hooks/observe";
import { useState, useRef } from "react";
import { motion, AnimatePresence } from "framer-motion";
import { test } from "@/utils/test";
import { getAssetUrl } from "@/utils/getAssetUrl";
import gasClosingAudio from '@/assets/sounds/gas-closing.mp3'
import gasMovingAudio from '@/assets/sounds/gas-moving.mp3'

test([
  {
    action: 'game:gasClosing',
    data: true
  },
  {
    action: 'game:gasMoving',
    data: true
  },
])

export default function GasClosing() {
  const [gasClosing, setGasClosing] = useState(false);
  const [gasMoving, setGasMoving] = useState(false);
  const [gameStarted, setGameStarted] = useState(false);
  const timeoutRef = useRef<NodeJS.Timeout | null>(null);
  const timeoutMovingRef = useRef<NodeJS.Timeout | null>(null);
  const audioClosingRef = useRef<HTMLAudioElement | null>(null);
  const audioMovingRef = useRef<HTMLAudioElement | null>(null);

  const startGame = async () => {
    try {
      if (audioClosingRef.current) {
        audioClosingRef.current.volume = 0.5;
        await audioClosingRef.current.play();
        audioClosingRef.current.pause();
        audioClosingRef.current.currentTime = 0;
      }
      if (audioMovingRef.current) {
        audioMovingRef.current.volume = 0.5;
        await audioMovingRef.current.play();
        audioMovingRef.current.pause();
        audioMovingRef.current.currentTime = 0;
      }
    } catch (error) {
    }

  };

  const playGasClosingAudio = async () => {
    try {
      if (audioClosingRef.current) {
        audioClosingRef.current.currentTime = 0;
        audioClosingRef.current.volume = 0.5;
        await audioClosingRef.current.play();
      }
    } catch (error) {
    }
  };

  const playGasMovingAudio = async () => {
    try {
      if (audioMovingRef.current) {
        audioMovingRef.current.currentTime = 0;
        audioMovingRef.current.volume = 0.5;
        await audioMovingRef.current.play();
      }
    } catch (error) {
    }
  };

  observe('game:gasClosing', async () => {

    if (timeoutRef.current) {
      clearTimeout(timeoutRef.current);
    }

    setGasClosing(true);
    await playGasClosingAudio();

    timeoutRef.current = setTimeout(() => {
      setGasClosing(false);
    }, 5000);
  });

  observe('game:gasMoving', async () => {

    if (timeoutMovingRef.current) {
      clearTimeout(timeoutMovingRef.current);
    }

    setGasMoving(true);
    await playGasMovingAudio();

    timeoutMovingRef.current = setTimeout(() => {
      setGasMoving(false);
    }, 10000);
  });


  return (
    <div className="fixed inset-0 flex  pt-[12.37rem] justify-center pointer-events-none z-50">
      <AnimatePresence>
        {(
          <>
            <audio
              ref={audioClosingRef}
              src={gasClosingAudio}
              preload="auto"
            />
            <audio
              ref={audioMovingRef}
              src={gasMovingAudio}
              preload="auto"
            />
            <motion.div
              initial={{
                opacity: 0,
                scale: 0.5,
                y: -20
              }}
              animate={{
                opacity: 1,
                scale: 1,
                y: 0
              }}
              exit={{
                opacity: 0,
                scale: 0.5,
                y: 20,
                transition: {
                  duration: 0.4,
                  ease: "easeInOut"
                }
              }}
              transition={{
                duration: 0.5,
                ease: "easeOut",
                type: "spring",
                stiffness: 120,
                damping: 20
              }}
              className="flex flex-col gap-4 items-center"
            >
              {
                gasClosing && (
                  <motion.div
                    initial={{
                      opacity: 0,
                      scale: 0.3
                    }}
                    animate={{
                      opacity: 1,
                      scale: 1
                    }}
                    exit={{
                      opacity: 0,
                      scale: 0.3,
                      transition: {
                        duration: 0.3,
                        ease: "easeInOut"
                      }
                    }}
                    transition={{
                      duration: 0.6,
                      ease: "easeOut",
                      type: "spring",
                      stiffness: 100,
                      damping: 15,
                      delay: 0.1
                    }}
                    className="flex mask rounded-md bg-black/50 items-center h-6 px-7 gap-3 bg-cover bg-center bg-no-repeat"
                  >
                    <svg width=".875rem" height=".75rem" viewBox="0 0 14 12" fill="none" xmlns="http://www.w3.org/2000/svg">
                      <path fillRule="evenodd" clipRule="evenodd" d="M3.57358 0.100101C3.91115 -0.108246 4.3395 0.0255497 4.52738 0.353237C4.91766 1.03377 5.37653 1.85814 5.82514 2.7237C4.65079 3.18198 3.82069 4.30692 3.82069 5.62201C3.82069 5.7451 3.82796 5.86652 3.8421 5.98589C2.88883 6.03144 1.96819 6.04996 1.19895 6.05572C0.817413 6.05827 0.487354 5.7629 0.500373 5.37427C0.571465 3.2375 1.73766 1.23283 3.57358 0.100101ZM10.1793 5.62201C10.1793 4.30694 9.34921 3.182 8.17486 2.72371C8.62346 1.85804 9.08205 1.03357 9.47262 0.352952C9.6605 0.0252664 10.0888 -0.108529 10.4264 0.099818C12.2623 1.23255 13.4285 3.23722 13.4996 5.37398C13.5126 5.76261 13.1826 6.05798 12.8011 6.05543C12.0318 6.04967 11.1111 6.03116 10.1579 5.9856C10.172 5.86633 10.1793 5.745 10.1793 5.62201ZM5.04316 8.07972C4.52851 8.87142 4.05393 9.6482 3.66608 10.3018C3.47532 10.6229 3.56984 11.0473 3.91549 11.2315C4.86181 11.737 5.92245 12.0012 6.99998 12C8.07755 12.0014 9.13819 11.7373 10.0845 11.2318C10.4302 11.0476 10.5247 10.6232 10.3339 10.302C9.94606 9.64828 9.47142 8.87154 8.9567 8.0798C8.41717 8.49354 7.73793 8.74014 6.99998 8.74014C6.26196 8.74014 5.58269 8.49351 5.04316 8.07972Z" fill="var(--primary-color)" />
                      <path d="M9.02317 5.62201C9.02317 6.71789 8.11736 7.60628 6.99998 7.60628C5.88261 7.60628 4.97679 6.71789 4.97679 5.62201C4.97679 4.52614 5.88261 3.63775 6.99998 3.63775C8.11736 3.63775 9.02317 4.52614 9.02317 5.62201Z" fill="var(--primary-color)" />
                    </svg>
                    <p className="text-white text-xs font-bold"><strong>O Gás tóxico</strong> fechará em 30 segundos...</p>
                  </motion.div>
                )
              }

              {gasMoving && (
                <motion.div
                  initial={{
                    opacity: 0,
                    scale: 0.3
                  }}
                  animate={{
                    opacity: 1,
                    scale: 1
                  }}
                  exit={{
                    opacity: 0,
                    scale: 0.3,
                    transition: {
                      duration: 0.3,
                      ease: "easeInOut"
                    }
                  }}
                  transition={{
                    duration: 0.6,
                    ease: "easeOut",
                    type: "spring",
                    stiffness: 100,
                    damping: 15,
                    delay: 0.2
                  }}
                  className="flex mask rounded-md justify-center w-fit bg-black/50 items-center h-6 px-7 gap-3 bg-cover bg-center bg-no-repeat"
                >
                  <svg width=".875rem" height=".75rem" viewBox="0 0 14 12" fill="none" xmlns="http://www.w3.org/2000/svg">
                    <path fillRule="evenodd" clipRule="evenodd" d="M3.57358 0.100101C3.91115 -0.108246 4.3395 0.0255497 4.52738 0.353237C4.91766 1.03377 5.37653 1.85814 5.82514 2.7237C4.65079 3.18198 3.82069 4.30692 3.82069 5.62201C3.82069 5.7451 3.82796 5.86652 3.8421 5.98589C2.88883 6.03144 1.96819 6.04996 1.19895 6.05572C0.817413 6.05827 0.487354 5.7629 0.500373 5.37427C0.571465 3.2375 1.73766 1.23283 3.57358 0.100101ZM10.1793 5.62201C10.1793 4.30694 9.34921 3.182 8.17486 2.72371C8.62346 1.85804 9.08205 1.03357 9.47262 0.352952C9.6605 0.0252664 10.0888 -0.108529 10.4264 0.099818C12.2623 1.23255 13.4285 3.23722 13.4996 5.37398C13.5126 5.76261 13.1826 6.05798 12.8011 6.05543C12.0318 6.04967 11.1111 6.03116 10.1579 5.9856C10.172 5.86633 10.1793 5.745 10.1793 5.62201ZM5.04316 8.07972C4.52851 8.87142 4.05393 9.6482 3.66608 10.3018C3.47532 10.6229 3.56984 11.0473 3.91549 11.2315C4.86181 11.737 5.92245 12.0012 6.99998 12C8.07755 12.0014 9.13819 11.7373 10.0845 11.2318C10.4302 11.0476 10.5247 10.6232 10.3339 10.302C9.94606 9.64828 9.47142 8.87154 8.9567 8.0798C8.41717 8.49354 7.73793 8.74014 6.99998 8.74014C6.26196 8.74014 5.58269 8.49351 5.04316 8.07972Z" fill="var(--primary-color)" />
                    <path d="M9.02317 5.62201C9.02317 6.71789 8.11736 7.60628 6.99998 7.60628C5.88261 7.60628 4.97679 6.71789 4.97679 5.62201C4.97679 4.52614 5.88261 3.63775 6.99998 3.63775C8.11736 3.63775 9.02317 4.52614 9.02317 5.62201Z" fill="var(--primary-color)" />
                  </svg>
                  <p className="text-white text-xs font-bold"><strong>O Gás tóxico</strong> está fechando</p>
                </motion.div>
              )}
            </motion.div>
          </>
        )}
      </AnimatePresence>
    </div>
  );
}