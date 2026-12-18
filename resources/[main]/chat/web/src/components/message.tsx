import { IMessage } from "../interfaces/global";

export default function Message({ icon, message, title, category, boxColor, background, color, created_at }: IMessage) {
  const accentColor = color && color !== "rgba(255, 255, 255, 0.1)" ? color : "rgba(255, 255, 255, 0.25)";
  const hasCustomColor = color && color !== "rgba(255, 255, 255, 0.1)" && !!color;

  return (
    <div
      className="chat-message-enter w-full flex rounded-[6px] overflow-hidden flex-none"
      style={{
        background: "linear-gradient(90deg, rgba(0, 0, 0, 0.82) 0%, rgba(0, 0, 0, 0.65) 100%)",
        border: "1px solid rgba(255, 255, 255, 0.06)",
      }}
    >
      <div
        className="w-[3.3px] shrink-0 self-stretch"
        style={{
          background: accentColor,
          boxShadow: hasCustomColor ? `0 0 8px ${accentColor}40` : "none",
        }}
      />
      <div className="flex items-start gap-2.5 py-2 px-3 flex-1 min-w-0">
        <div
          className="w-7 h-7 rounded-full shrink-0 flex items-center justify-center mt-0.5"
          style={{
            background: "rgba(255, 255, 255, 0.06)"
          }}
        >
          <img
            src={`./icons/${icon || "default"}.svg`}
            alt={icon || "default"}
            className="w-[15px] h-[15px]"
            style={{
              filter: hasCustomColor ? "none" : "brightness(0.7)",
            }}
          />
        </div>
        <div className="flex-1 min-w-0">
          <div className="flex items-center justify-between gap-2">
            <p
              className="text-white/90 text-[12px] font-medium uppercase truncate"
              style={{ letterSpacing: "0.3px" }}
              dangerouslySetInnerHTML={{ __html: title || "Chat" }}
            />
            <p className="text-white/25 text-[10px] font-normal tabular-nums shrink-0">
              {created_at?.toLocaleTimeString([], {
                hour: "2-digit",
                minute: "2-digit",
              })}
            </p>
          </div>
          <p
            className="text-white/70 text-[11.5px] font-light leading-[1.45] mt-0.5"
            style={{ letterSpacing: "-0.1px" }}
            dangerouslySetInnerHTML={{ __html: message }}
          />
        </div>
      </div>
    </div>
  );
}
