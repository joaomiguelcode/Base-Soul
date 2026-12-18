import { observe } from "@/hooks/observe";
import { test } from "@/utils/test";
import { useState } from "react";
import { motion, AnimatePresence } from "framer-motion";

interface INotifyKill {
  victim: {
    org: string;
    name: string;
    userId: number
  }
  killer: {
    org: string;
    name: string;
    userId: number
  }
  time?: number
}

test([
  {
    action: 'game:notifyKill',
    data: {
      victim: {
        org: 'org',
        name: 'name',
        userId: 123
      },
      killer: {
        org: 'org',
        name: 'name',
        userId: 123
      }
    }
  }
])

export default function NotifyKill() {
  const [notifyKill, setNotifyKill] = useState<INotifyKill[]>([]);

  observe('game:notifyKill', (data) => {
    const time = new Date().getTime();
    setNotifyKill((prev) => [...prev, { ...data, time }]);

    setTimeout(() => {
      setNotifyKill((prev) => prev.filter((item) => item.time !== time));
    }, 2500);
  })

  return (
    <div className="flex flex-col gap-2 absolute right-4 top-36 items-end">
      <AnimatePresence mode="popLayout">
        {notifyKill.map((item) => (
          <motion.div
            key={item.time}
            initial={{
              opacity: 0,
              x: 100,
              scale: 0.8
            }}
            animate={{
              opacity: 1,
              x: 0,
              scale: 1
            }}
            exit={{
              opacity: 0,
              x: 100,
              scale: 0.8,
              transition: {
                duration: 0.3,
                ease: "easeInOut"
              }
            }}
            transition={{
              duration: 0.4,
              ease: "easeOut",
              type: "spring",
              stiffness: 100,
              damping: 15
            }}
            layout
            className="p-1.5 bg-black/50 rounded flex  items-center gap-3"
          >
            <div className="flex items-center gap-2">
              <div className="py-1 px-1.5 bg-primary rounded text-xs text-white uppercase">{item.killer.org}</div>
              <p className="text-xs text-white">{item.killer.name} <span className="text-white/35">#{item.killer.userId}</span></p>
            </div>
            <svg width=".5625rem" height=".75rem" viewBox="0 0 9 12" fill="none" xmlns="http://www.w3.org/2000/svg">
              <path d="M8.99914 4.09974C8.99914 1.84458 7.28502 0 4.42829 0C1.57157 0 0 1.84458 0 4.09974C0 6.3549 0.628798 6.06548 0.628798 7.33821C0.628798 7.81548 0.171412 7.58403 0.171412 8.61093C0.171412 9.73807 1.72833 9.57942 2.18572 10.0414C2.64225 10.5043 2.59918 11.3577 2.59918 11.3577C2.59918 11.3577 2.68531 11.7043 2.84251 11.6027C2.84251 11.6027 2.94243 11.8485 3.05699 11.7038C3.05699 11.7038 3.17113 11.9492 3.28526 11.7474C3.28526 11.7474 3.39982 12.022 3.58544 11.8198C3.58544 11.8198 3.77064 12.0944 3.98598 11.8777C3.98598 11.8777 4.22845 12.1087 4.49978 11.9357C4.77112 12.1087 5.01402 11.8777 5.01402 11.8777C5.22807 12.0944 5.41456 11.8198 5.41456 11.8198C5.59975 12.0224 5.71345 11.7474 5.71345 11.7474C5.82888 11.9496 5.94171 11.7038 5.94171 11.7038C6.05671 11.8485 6.15706 11.6027 6.15706 11.6027C6.31383 11.7038 6.39953 11.3573 6.39953 11.3573C6.39953 11.3573 6.35646 10.5048 6.81385 10.0419C7.27123 9.57986 8.82773 9.73851 8.82773 8.61093C8.82773 7.58447 8.3712 7.81548 8.3712 7.33821C8.3712 6.06548 9 6.3549 9 4.09974H8.99914ZM2.27444 8.39387C1.50653 8.51809 1.15897 8.30016 1.07499 7.74356C0.856199 6.293 2.17538 6.05851 2.83218 6.13827C3.14658 6.17663 3.68924 6.51399 3.68924 6.93372C3.68924 8.06131 2.98895 8.27837 2.27444 8.39387ZM4.91367 10.2724C4.77155 10.2724 4.54328 10.085 4.52864 9.73807C4.51443 10.085 4.25731 10.2729 4.11518 10.2729C3.97177 10.2729 3.75772 10.129 3.74307 9.78166C3.72886 9.43471 4.18582 8.03254 4.51486 8.03254C4.84304 8.03254 5.30043 9.43471 5.28578 9.78166C5.27114 10.1286 5.05752 10.2729 4.9141 10.2729L4.91367 10.2724ZM7.88539 7.74356C7.80184 8.30016 7.45341 8.51809 6.68551 8.39387C5.97143 8.27793 5.27157 8.06131 5.27157 6.93372C5.27157 6.51399 5.81423 6.17663 6.12863 6.13827C6.78542 6.05851 8.10504 6.293 7.88539 7.74356Z" fill="white" />
            </svg>
            <div className="flex items-center gap-2">
              <div className="py-1 px-1.5 bg-primary rounded text-xs text-white uppercase">{item.victim.org}</div>
              <p className="text-xs text-white">{item.victim.name} <span className="text-white/35">#{item.victim.userId}</span></p>
            </div>
          </motion.div>
        ))}
      </AnimatePresence>
    </div>
  )
}