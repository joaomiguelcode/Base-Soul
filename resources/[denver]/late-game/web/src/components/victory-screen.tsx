import { observe } from "@/hooks/observe";
import { getAssetUrl } from "@/utils/getAssetUrl";
import { test } from "@/utils/test";
import { useRef, useState } from "react";

test([
  {
    action: 'game:victory',
    data: true,
  }
])

export default function VictoryScreen() {
  const [visible, setVisible] = useState(false);
  const timeoutRef = useRef<NodeJS.Timeout | null>(null);
  const videoRef = useRef<HTMLVideoElement | null>(null);

  observe('game:victory', async () => {
    setVisible(true);

    requestAnimationFrame(async () => {
      const video = videoRef.current;
      if (video) {
        video.currentTime = 0;

        try {
          await video.play();

          if (timeoutRef.current) {
            clearTimeout(timeoutRef.current);
          }

          timeoutRef.current = setTimeout(() => {
            setVisible(false);
          }, 6000);
        } catch (error) {
          console.error('Error playing victory video:', error);

          if (timeoutRef.current) {
            clearTimeout(timeoutRef.current);
          }

          timeoutRef.current = setTimeout(() => {
            setVisible(false);
          }, 6000);
        }
      }
    });
  })

  if (!visible) {
    return null;
  }

  return (
    <video
      ref={videoRef}
      style={{ zoom: 0.8 }}
      className="w-[45rem] h-[14.875rem] absolute top-[20%] left-1/2 -translate-x-1/2 -translate-y-1/2 z-50"
      src={getAssetUrl('/video/win.webm')}
      preload="auto"
      muted
      playsInline
    />
  )
}