import { useEffect, useState } from "react";
import { isEnvBrowser } from "../utils/misc";

const announceColors: Record<string, { color: string; title: string; titleColor: string; bgColor: string; borderColor: string; iconSize: number }> = {
  "hunger": { color: "rgba(245, 165, 0)", title: "FOME", titleColor: "rgba(255, 255, 255)", bgColor: "rgba(245, 165, 0, 0.15)", borderColor: "rgba(245, 165, 0, 0.6)", iconSize: 32 },
  "thirst": { color: "rgba(102, 154, 225)", title: "SEDE", titleColor: "rgba(255, 255, 255)", bgColor: "rgba(102, 154, 225, 0.15)", borderColor: "rgba(102, 154, 225, 0.6)", iconSize: 32 },
  "tarot": { color: "rgba(86, 196, 242)", title: "TAROT", titleColor: "rgba(86, 196, 242)", bgColor: "rgba(86, 196, 242, 0.15)", borderColor: "rgba(86, 196, 242, 0.6)", iconSize: 64 },
  "soul": { color: "rgba(86, 196, 242)", title: "SOUL", titleColor: "rgba(86, 196, 242)", bgColor: "rgba(86, 196, 242, 0.15)", borderColor: "rgba(86, 196, 242, 0.6)", iconSize: 64 },
  "eventos": { color: "rgb(241, 131, 64)", title: "EVENTOS", titleColor: "rgb(241, 131, 64)", bgColor: "rgba(241, 131, 64, 0.15)", borderColor: "rgba(241, 131, 64, 0.6)", iconSize: 64 },
  "souldeserto": { color: "rgb(255, 215, 0)", title: "SOUL DESERTO", titleColor: "rgb(255, 215, 0)", bgColor: "rgba(255, 215, 0, 0.15)", borderColor: "rgba(255, 215, 0, 0.6)", iconSize: 64 },
  "blesseds": { color: "rgb(255, 162, 0)", title: "BLESSED'S", titleColor: "rgb(255, 162, 0)", bgColor: "rgba(255, 166, 0, 0.15)", borderColor: "rgba(255, 162, 0, 0.6)", iconSize: 64 },
  "soulcarnaval": { color: "rgb(136, 25, 248)", title: "CARNASOUL 2026", titleColor: "rgb(136, 25, 248)", bgColor: "rgba(136, 25, 248, 0.15)", borderColor: "rgba(136, 25, 248, 0.6)", iconSize: 64 },
  "natal": { color: "rgba(255, 0, 0, 1)", title: "Feliz Natal", titleColor: "rgba(255, 255, 255, 1)", bgColor: "rgba(255, 0, 0, 0.7)", borderColor: "rgba(241, 64, 64, 0.8)", iconSize: 64 },
  "hps": { color: "rgba(254, 204, 220)", title: "HOSPITAL", titleColor: "rgba(254, 204, 220)", bgColor: "rgba(254, 204, 220, 0.15)", borderColor: "rgba(254, 204, 220, 0.6)", iconSize: 48 },
  "tokyocafe": { color: "rgba(254, 204, 220)", title: "TOKYO CAFE", titleColor: "rgba(254, 204, 220)", bgColor: "rgba(254, 204, 220, 0.15)", borderColor: "rgba(254, 204, 220, 0.6)", iconSize: 48 },
  "yummy": { color: "rgba(254, 204, 220)", title: "YUMMY", titleColor: "rgba(254, 204, 220)", bgColor: "rgba(254, 204, 220, 0.15)", borderColor: "rgba(119, 157, 241, 0.6)", iconSize: 48 },
  "hpn": { color: "rgba(37, 150, 190)", title: "HOSPITAL", titleColor: "rgba(37, 150, 190)", bgColor: "rgba(37, 150, 190, 0.15)", borderColor: "rgba(37, 150, 190, 0.6)", iconSize: 48 },
  "dpsinfo": { color: "rgba(1, 192, 254)", title: "D.P.S Informa:", titleColor: "rgba(1, 192, 254)", bgColor: "rgba(1, 192, 254, 0.15)", borderColor: "rgba(1, 192, 254, 0.4)", iconSize: 52 },
  "soulnews": { color: "rgba(241, 225, 216)", title: "SOUL NEWS", titleColor: "rgba(1, 171, 255)", bgColor: "rgba(241, 225, 216, 0.25)", borderColor: "rgba(241, 225, 216, 0.4)", iconSize: 52 },
  "mec01": { color: "rgba(254, 146, 1)", title: "Mecanica Sul", titleColor: "rgba(181, 182, 182)", bgColor: "rgba(254, 146, 1, 0.25)", borderColor: "rgba(254, 146, 1, 0.4)", iconSize: 48 },
  "mec02": { color: "rgba(255, 0, 0)", title: "Mecanica Norte", titleColor: "rgba(181, 182, 182)", bgColor: "rgba(255, 0, 0, 0.25)", borderColor: "rgba(255, 0, 0, 0.4)", iconSize: 48 },
  "bomb": { color: "rgba(254, 0, 9)", title: "Corpo de Bombeiros", titleColor: "rgba(238, 237, 235)", bgColor: "rgba(254, 0, 9, 0.25)", borderColor: "rgba(254, 0, 9, 0.4)", iconSize: 64 },
  "juridico": { color: "rgba(185, 139, 40)", title: "Juridico", titleColor: "rgba(255, 255, 255)", bgColor: "rgba(185, 139, 40, 0.25)", borderColor: "rgba(185, 139, 40, 0.4)", iconSize: 48 },
  "uwucafe": { color: "rgba(254, 196, 197)", title: "UWU CAFE", titleColor: "rgba(254, 196, 197)", bgColor: "rgba(254, 196, 197, 0.25)", borderColor: "rgba(254, 196, 197, 0.5)", iconSize: 64 },
  "vanilla": { color: "rgba(255, 24, 19)", title: "VANILLA SUL", titleColor: "rgba(255, 24, 19)", bgColor: "rgba(255, 24, 19, 0.25)", borderColor: "rgba(255, 24, 19, 0.5)", iconSize: 64 },
  "capivara": { color: "rgba(199, 142, 109)", title: "CAPIVARA", titleColor: "rgba(199, 142, 109)", bgColor: "rgba(199, 142, 109, 0.25)", borderColor: "rgba(199, 142, 109, 0.5)", iconSize: 64 },
  "paradise": { color: "rgba(0, 199, 225)", title: "PARADISE", titleColor: "rgba(0, 199, 225)", bgColor: "rgba(0, 199, 225, 0.25)", borderColor: "rgba(0, 199, 225, 0.5)", iconSize: 64 },
  "coffeeshop": { color: "rgba(240, 112, 123)", title: "COFFEE SHOP", titleColor: "rgba(240, 112, 123)", bgColor: "rgba(240, 112, 123, 0.25)", borderColor: "rgba(240, 112, 123, 0.5)", iconSize: 64 },
  "cinesoul": { color: "rgba(253, 235, 4)", title: "CINESOUL", titleColor: "rgba(253, 235, 4)", bgColor: "rgba(253, 235, 4, 0.25)", borderColor: "rgba(253, 235, 4, 0.5)", iconSize: 64 },
  "minichefs": { color: "rgba(182, 2, 245)", title: "MINICHEFS", titleColor: "rgba(182, 2, 245)", bgColor: "rgba(182, 2, 245, 0.25)", borderColor: "rgba(182, 2, 245, 0.5)", iconSize: 64 },
  "hookies": { color: "rgba(123, 188, 252)", title: "HOOKIES", titleColor: "rgba(255, 255, 255)", bgColor: "rgba(0, 0, 0, 0.36)", borderColor: "rgba(0, 0, 0, 0.6)", iconSize: 64 },
  "clubinho": { color: "rgba(48, 200, 50)", title: "CLUBINHO", titleColor: "rgba(48, 200, 50)", bgColor: "rgba(48, 200, 50, 0.25)", borderColor: "rgba(48, 200, 50, 0.5)", iconSize: 64 },
  "escolinha": { color: "rgba(48, 200, 50)", title: "ESCOLINHA", titleColor: "rgba(48, 200, 50)", bgColor: "rgba(48, 200, 50, 0.25)", borderColor: "rgba(48, 200, 50, 0.5)", iconSize: 64 },
  "airDrop": { color: "rgba(123, 188, 252)", title: "Airdrop", titleColor: "rgba(255, 255, 255)", bgColor: "rgba(0, 0, 0, 0.36)", borderColor: "rgba(0, 0, 0, 0.6)", iconSize: 24 },
  "AVISO": { color: "rgba(123, 188, 252)", title: "AVISO", titleColor: "rgba(255, 255, 255)", bgColor: "rgba(123, 188, 252, 0.15)", borderColor: "rgba(123, 188, 252, 0.6)", iconSize: 24 },
  "bombeiro": { color: "rgba(123, 188, 252)", title: "AVISO", titleColor: "rgba(255, 255, 255)", bgColor: "rgba(123, 188, 252, 0.15)", borderColor: "rgba(123, 188, 252, 0.6)", iconSize: 24 },
  "cupula": { color: "rgba(240, 38, 51)", title: "CUPULA", titleColor: "rgba(255, 255, 255)", bgColor: "rgba(240, 38, 51, 0.15)", borderColor: "rgba(240, 38, 51, 0.6)", iconSize: 24 },
  "correio": { color: "rgba(255, 105, 135)", title: "CORREIO ELEGANTE", titleColor: "rgba(255, 182, 193)", bgColor: "rgba(255, 105, 135, 0.2)", borderColor: "rgba(255, 182, 193, 0.6)", iconSize: 48 },
};

const defaultColor = announceColors["AVISO"];

function getAnnounceIcon(type: string): string {
  return `./assets/announce/${type}.png`;
}

export interface NotifyAnnounceProps {
  announceType: string;
  message: string;
  time: number;
}

export default function NotifyAnnounce({ announceType, message, time }: NotifyAnnounceProps) {
  const [visible, setVisible] = useState(isEnvBrowser());
  const [animating, setAnimating] = useState(false);

  const colorData = announceColors[announceType] || defaultColor;
  const iconSrc = getAnnounceIcon(announceType);

  useEffect(() => {
    setVisible(true);
    const hideTimer = setTimeout(() => {
      setAnimating(true);
    }, time - 300);
    const removeTimer = setTimeout(() => {
      setVisible(false);
    }, time);
    return () => {
      clearTimeout(hideTimer);
      clearTimeout(removeTimer);
    };
  }, []);

  if (!visible) return null;

  const glowColor04 = colorData.color.replace(")", ", 0.4)");
  const glowColor02 = colorData.color.replace(")", ", 0.2)");
  const glowColor01 = colorData.color.replace(")", ", 0.1)");

  return (
    <div
      className={animating ? "animate-fade-right" : "animate-fade-left"}
      style={{
        maxWidth: "300px",
        minHeight: "32px",
        borderRadius: "8px",
        display: "flex",
        alignItems: "center",
        padding: "12px",
        gap: "10px",
        position: "relative",
        background: colorData.bgColor,
        border: `1px solid ${colorData.borderColor}`,
        boxShadow: `0 0 20px ${glowColor04}, 0 0 40px ${glowColor02}, inset 0 0 20px ${glowColor01}`,
      }}
    >
      <img
        src={iconSrc}
        alt=""
        style={{
          width: `${colorData.iconSize}px`,
          height: `${colorData.iconSize}px`,
          objectFit: "contain",
          flexShrink: 0,
          filter: "drop-shadow(0 3px 6px rgba(0, 0, 0, 0.4))",
        }}
      />
      <div style={{ display: "flex", flexDirection: "column", gap: "5px", flex: 1 }}>
        <h6
          style={{
            color: colorData.titleColor,
            fontSize: "0.9rem",
            fontWeight: 700,
            textTransform: "uppercase",
            letterSpacing: "0.7px",
            lineHeight: "normal",
            textShadow: "0 2px 4px rgba(0, 0, 0, 0.5), 0 1px 2px rgba(0, 0, 0, 0.4)",
            margin: 0,
          }}
        >
          {colorData.title}
        </h6>
        <p
          style={{
            color: "rgba(255, 255, 255, 1)",
            fontSize: "0.9rem",
            fontWeight: 400,
            lineHeight: 1.4,
            textShadow: "0 1px 3px rgba(0, 0, 0, 0.5), 0 1px 2px rgba(0, 0, 0, 0.4)",
            margin: 0,
          }}
          dangerouslySetInnerHTML={{ __html: message }}
        />
      </div>
      <div
        style={{
          width: "0%",
          height: "3px",
          position: "absolute",
          bottom: 0,
          left: "7.5%",
          borderRadius: "5px",
          background: colorData.color,
          boxShadow: `0 0 8px ${colorData.color}, 0 0 4px ${colorData.color}`,
          animation: `announceProgress ${time}ms linear forwards`,
        }}
      />
    </div>
  );
}
