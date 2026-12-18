import { AnimatePresence, motion } from "framer-motion";
import { useMemo } from "react";

interface TextMorphProps {
  children: string;
  className?: string;
  as?: keyof JSX.IntrinsicElements;
}

export function TextMorph({
  children,
  className,
  as: Component = "p",
}: TextMorphProps) {
  const characters = useMemo(() => children.split(""), [children]);

  return (
    <Component className={className}>
      <AnimatePresence mode="popLayout" initial={false}>
        {characters.map((char, index) => (
          <motion.span
            key={`${char}-${index}`}
            initial={{ opacity: 0, y: -20, filter: "blur(4px)" }}
            animate={{ opacity: 1, y: 0, filter: "blur(0px)" }}
            exit={{ opacity: 0, y: 20, filter: "blur(4px)" }}
            transition={{
              duration: 0.3,
              ease: "easeInOut",
            }}
            className="inline-block"
            style={{ minWidth: char === " " ? "0.3em" : undefined }}
          >
            {char === " " ? "\u00A0" : char}
          </motion.span>
        ))}
      </AnimatePresence>
    </Component>
  );
}
