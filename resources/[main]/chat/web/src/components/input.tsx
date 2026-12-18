import React, { forwardRef, Ref, useState, useRef, useEffect } from "react";
import Emoji from "/images/emoji.png";

interface IInput {
  inputVisibled: boolean;
  setInputVisibled: (inputVisibled: boolean) => void;

  emojiVisibled: boolean;
  setEmojiVisibled: (emojiVisibled: boolean) => void;

  handleSend: () => void;

  channels: string[];
  channelColors: Record<string, string>;
  activeChannel: string;
  setActiveChannel: (channel: string) => void;
}

const Input = forwardRef(function Input(
  { inputVisibled, setEmojiVisibled, emojiVisibled, handleSend, channels, channelColors, activeChannel, setActiveChannel }: IInput,
  ref: Ref<HTMLInputElement>
) {
  const [dropdownOpen, setDropdownOpen] = useState(false);
  const dropdownRef = useRef<HTMLDivElement>(null);

  useEffect(() => {
    function handleClickOutside(e: MouseEvent) {
      if (dropdownRef.current && !dropdownRef.current.contains(e.target as Node)) {
        setDropdownOpen(false);
      }
    }
    document.addEventListener("mousedown", handleClickOutside);
    return () => document.removeEventListener("mousedown", handleClickOutside);
  }, []);

  useEffect(() => {
    setDropdownOpen(false);
  }, [inputVisibled]);

  if (!inputVisibled) return null;

  const allChannels = ["Local", ...channels];
  const activeColor = channelColors[activeChannel] || "#FFFFFF";

  return (
    <div className="flex flex-col gap-1.5">
      <div className="flex items-center gap-1.5">
        {allChannels.length > 1 && (
          <div ref={dropdownRef} className="relative">
            <button
              onClick={() => setDropdownOpen(!dropdownOpen)}
              className="channel-select-btn flex items-center gap-1.5 h-[2.25rem] px-2.5 rounded-[6px] cursor-pointer shrink-0 transition-all duration-200"
              style={{
                background: "linear-gradient(90deg, rgba(0, 0, 0, 0.85) 0%, rgba(0, 0, 0, 0.7) 100%)",
                border: dropdownOpen
                  ? `1px solid ${activeColor}66`
                  : "1px solid rgba(255, 255, 255, 0.08)",
                boxShadow: dropdownOpen ? `0 0 8px ${activeColor}25` : "none",
              }}
            >
              <div
                className="w-1.5 h-1.5 rounded-full shrink-0"
                style={{
                  background: activeColor,
                  boxShadow: activeChannel !== "Local" ? `0 0 6px ${activeColor}80` : "none",
                }}
              />
              <span
                className="text-[11px] font-semibold uppercase whitespace-nowrap"
                style={{
                  color: activeColor,
                  letterSpacing: "0.5px",
                }}
              >
                {activeChannel}
              </span>
              <svg
                width="8"
                height="8"
                viewBox="0 0 10 10"
                fill="none"
                className="transition-transform duration-200 ml-0.5"
                style={{
                  transform: dropdownOpen ? "rotate(180deg)" : "rotate(0deg)",
                  opacity: 0.5,
                }}
              >
                <path d="M2 3.5L5 6.5L8 3.5" stroke="white" strokeWidth="1.2" strokeLinecap="round" strokeLinejoin="round" />
              </svg>
            </button>

            {dropdownOpen && (
              <div
                className="channel-dropdown absolute bottom-[calc(100%+4px)] left-0 min-w-[9rem] rounded-[6px] overflow-hidden z-50"
                style={{
                  background: "linear-gradient(180deg, rgba(10, 10, 10, 0.95) 0%, rgba(5, 5, 5, 0.98) 100%)",
                  border: "1px solid rgba(255, 255, 255, 0.08)",
                  boxShadow: "0 -4px 20px rgba(0, 0, 0, 0.6), 0 0 1px rgba(255, 255, 255, 0.05)",
                  backdropFilter: "none",
                }}
              >
                <div className="py-1 max-h-[10rem] overflow-y-auto channel-dropdown-scroll">
                  {allChannels.map((channel) => {
                    const isActive = activeChannel === channel;
                    const chColor = channelColors[channel] || "#FFFFFF";
                    return (
                      <button
                        key={channel}
                        onClick={() => {
                          setActiveChannel(channel);
                          setDropdownOpen(false);
                        }}
                        className="w-full flex items-center gap-2 px-3 py-[6px] cursor-pointer transition-all duration-150 hover:bg-white/[0.06]"
                        style={{
                          background: isActive ? `${chColor}1A` : "transparent",
                        }}
                      >
                        <div
                          className="w-1.5 h-1.5 rounded-full shrink-0"
                          style={{
                            background: isActive ? chColor : `${chColor}66`,
                            boxShadow: isActive ? `0 0 4px ${chColor}66` : "none",
                          }}
                        />
                        <span
                          className="text-[11px] font-medium uppercase"
                          style={{
                            color: isActive ? chColor : "rgba(255, 255, 255, 0.55)",
                            letterSpacing: "0.4px",
                          }}
                        >
                          {channel}
                        </span>
                        {isActive && (
                          <svg width="8" height="8" viewBox="0 0 10 10" fill="none" className="ml-auto">
                            <path d="M2 5L4 7L8 3" stroke={chColor} strokeWidth="1.3" strokeLinecap="round" strokeLinejoin="round" />
                          </svg>
                        )}
                      </button>
                    );
                  })}
                </div>
              </div>
            )}
          </div>
        )}
        <div
          className="chat-input-glow flex-1 flex items-center gap-2 h-[2.25rem] rounded-[6px] px-3 transition-all duration-200"
          style={{
            background: "linear-gradient(90deg, rgba(0, 0, 0, 0.85) 0%, rgba(0, 0, 0, 0.7) 100%)",
            border: "1px solid rgba(255, 255, 255, 0.08)",
          }}
        >
          {allChannels.length <= 1 && (
            <div
              className="w-1.5 h-1.5 rounded-full shrink-0"
              style={{
                background: activeColor,
              }}
            />
          )}
          <input
            ref={ref}
            type="text"
            placeholder={activeChannel === "Local" ? "Mensagem..." : `${activeChannel}...`}
            onKeyDown={(e) => e.key === "Enter" && handleSend()}
            className="bg-transparent flex-1 text-[13px] text-white/90 font-light placeholder:text-white/25 outline-none"
            style={{ letterSpacing: "-0.2px" }}
          />
          <div className="flex items-center gap-2">
            <img
              onClick={() => setEmojiVisibled(!emojiVisibled)}
              src={Emoji}
              className="w-4 h-4 opacity-30 hover:opacity-60 transition-opacity duration-200 cursor-pointer"
              alt="Emoji"
            />
            <div
              onClick={handleSend}
              className="w-6 h-6 rounded flex items-center justify-center cursor-pointer transition-all duration-200 hover:bg-white/5"
            >
              <svg width="12" height="12" viewBox="0 0 15 15" fill="none" xmlns="http://www.w3.org/2000/svg">
                <path
                  d="M15.0019 7.50002L0.182495 1.04065L2.24187 6.87502H6.87499V8.12502H2.24187L0.182495 13.96L15.0019 7.50002Z"
                  fill={activeColor}
                  fillOpacity="0.7"
                />
              </svg>
            </div>
          </div>
        </div>
      </div>
    </div>
  );
});

export default Input;
