import { ReactNode } from "react";
import IOSDock from "../IOSDock";
import { Toaster } from "sonner";

interface IOSLayoutProps {
  children: ReactNode;
}

export default function IOSLayout({ children }: IOSLayoutProps) {
  return (
    <div className="w-screen h-screen flex items-end justify-end p-12">
      <div className="w-[38vh] min-w-[26rem] h-[65vh] min-h-[44rem] bg-black rounded-[2rem] p-3 shadow-2xl flex flex-col relative">
        <div className="absolute top-0 left-1/2 transform -translate-x-1/2 w-1/3 h-7 rounded-b-xl z-10"></div>

        <div
          id="ios-phone-container"
          className="w-full h-full rounded-[1.5rem] overflow-hidden flex flex-col relative"
        >
          <div className="h-6 bg-background flex items-center justify-between px-4 relative z-10">
            <div className="text-xs">9:41</div>
            <div className="flex space-x-1">
              <div className="text-xs">●●●</div>
            </div>
          </div>

          <div className="flex-1 bg-background relative overflow-y-scroll scrollbar-hide pb-20">
            <Toaster
              position="top-center"
              toastOptions={{
                style: {
                  position: 'absolute',
                  top: '12px',
                  left: '50%',
                  transform: 'translateX(-50%)',
                  maxWidth: 'calc(100% - 2rem)',
                  margin: 0,
                },
                className: 'sonner-toast',
              }}
            />
            {children}
          </div>

          <IOSDock />
        </div>

        <div className="absolute bottom-1 left-1/2 transform -translate-x-1/2 w-1/3 h-1 bg-gray-600 rounded-full"></div>
      </div>
    </div>
  );
}
