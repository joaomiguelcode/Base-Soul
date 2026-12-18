import { isEnvBrowser } from "./utils/misc";

import Message from "./components/message";
import { useCallback, useEffect, useRef, useState } from "react";
import clsx from 'clsx'
import { IMessage } from "./interfaces/global";
import Input from "./components/input";
import { listener } from "./hooks/listener";
import { useHistory } from "./hooks/useHistory";
import { fetchNui } from "./utils/fetchNui";
import { debugData } from "./utils/debugData";

import data from "@emoji-mart/data";
import Picker from "@emoji-mart/react";

debugData([
  {
    action: "chat:show",
    data: {
      permissions: [
        "Admin",
        "Police",
        "ROCAM",
        "COE",
        "GOT",
        "GRR",
        "GRA",
        "DIP",
        "UICR",
        "Altocomando",
        "Taticas",
        "APH",
        "Paramedic01",
        "Paramedic02",
      ],
      channelColors: {
        Local: "#FFFFFF",
        Admin: "#E53E3E",
        Police: "#2E43E6",
        ROCAM: "#1DBAE5",
        COE: "#F6AD55",
        GOT: "#48BB78",
        GRR: "#ED64A6",
        GRA: "#9F7AEA",
        DIP: "#4A5568",
        UICR: "#D69E2E",
        Altocomando: "#E5AE1E",
        Taticas: "#FC8181",
        APH: "#F56565",
        Paramedic01: "#E53E3E",
        Paramedic02: "#C53030",
      },
    },
  },
  {
    action: "create:message",
    data: {
      message: "Olá, tudo bem?",
      title: "Teste",
      type: "tip",
      icon: "tip",
    },
  },
  {
    action: "create:message",
    data: {
      message: "Olá, tudo bem?",
      title: "Teste",
      type: "vip",
      icon: "cart",
    },
  },
  {
    action: "create:message",
    data: {
      message: "Olá, tudo bem?",
      type: "box",
      icon: "box",
    },
  },
  {
    action: "create:message",
    data: {
      message: "Olá, tudo bem?",
      title: "Teste",
      type: "relacionamento",
      icon: "finishrelationship",
    },
  },
  {
    action: "create:message",
    data: {
      message: "Olá, tudo bem?",
      title: "Teste",
      type: "",
    },
  },
  {
    action: "create:message",
    data: {
      message: "Olá, tudo bem? Olá, tudo bem? Olá, tudo bem? Olá, tudo bem? Olá, tudo bem? Olá, tudo bem? Olá, tudo bem? Olá, tudo bem? Olá, tudo bem? Olá, tudo bem? Olá, tudo bem? Olá, tudo bem? Olá, tudo bem? Olá, tudo bem? Olá, tudo bem?",
      title: "Teste",
      prefixColor: "blue",
      type: "",
    },
  },
  {
    action: "create:message",
    data: {
      message: "ssss?",
      title: "Teste",
      prefixColor: "blue",
      type: "",
    },
  },
  {
    action: 'create:message',
    data: {
      icon: 'staff',
      title: 'AVISO STAFF',
      category: 'STAFF',
      message: 'TESTE',
      color: "#1EF026",
      boxColor: "#1EF026",
      background: 'radial-gradient(42.31% 191.71% at 87.65% 86.92%, rgba(255, 255, 255, 0.05) 0%, rgba(255, 255, 255, 0.00) 100%), linear-gradient(90deg, rgba(56, 56, 56, 0.20) 0%, rgba(56, 56, 56, 0.00) 100%), linear-gradient(90deg, rgba(0, 0, 0, 0.80) 0%, rgba(0, 0, 0, 0.60) 100%)'
    }
  },
  {
    action: 'create:message',
    data: {
      icon: 'staff',
      title: 'AVISO STAFF',
      category: 'STAFF',
      message: 'TESTE',
      color: "#1EF026",
      boxColor: "#1EF026",
      background: 'radial-gradient(42.31% 191.71% at 87.65% 86.92%, rgba(255, 255, 255, 0.05) 0%, rgba(255, 255, 255, 0.00) 100%), linear-gradient(90deg, rgba(56, 56, 56, 0.20) 0%, rgba(56, 56, 56, 0.00) 100%), linear-gradient(90deg, rgba(0, 0, 0, 0.80) 0%, rgba(0, 0, 0, 0.60) 100%)'
    }
  },
  {
    action: 'create:message',
    data: {
      icon: 'staff',
      title: 'AVISO STAFF',
      category: 'STAFF',
      message: 'TESTE',
      color: "#1EF026",
      boxColor: "#1EF026",
      background: 'radial-gradient(42.31% 191.71% at 87.65% 86.92%, rgba(255, 255, 255, 0.05) 0%, rgba(255, 255, 255, 0.00) 100%), linear-gradient(90deg, rgba(56, 56, 56, 0.20) 0%, rgba(56, 56, 56, 0.00) 100%), linear-gradient(90deg, rgba(0, 0, 0, 0.80) 0%, rgba(0, 0, 0, 0.60) 100%)'
    }
  },
  {
    action: 'create:message',
    data: {
      icon: 'staff',
      title: 'AVISO STAFF',
      category: 'STAFF',
      message: 'TESTE',
      color: "#1EF026",
      boxColor: "#1EF026",
      background: 'radial-gradient(42.31% 191.71% at 87.65% 86.92%, rgba(255, 255, 255, 0.05) 0%, rgba(255, 255, 255, 0.00) 100%), linear-gradient(90deg, rgba(56, 56, 56, 0.20) 0%, rgba(56, 56, 56, 0.00) 100%), linear-gradient(90deg, rgba(0, 0, 0, 0.80) 0%, rgba(0, 0, 0, 0.60) 100%)'
    }
  },
  {
    action: 'create:message',
    data: {
      icon: 'staff',
      title: 'AVISO STAFF',
      category: 'STAFF',
      message: 'flavio diz: essa mensagem é um teste para ver se quebra o tamanho',
      color: "#1EF026",
      boxColor: "#1EF026",
      background: 'radial-gradient(42.31% 191.71% at 87.65% 86.92%, rgba(255, 255, 255, 0.05) 0%, rgba(255, 255, 255, 0.00) 100%), linear-gradient(90deg, rgba(56, 56, 56, 0.20) 0%, rgba(56, 56, 56, 0.00) 100%), linear-gradient(90deg, rgba(0, 0, 0, 0.80) 0%, rgba(0, 0, 0, 0.60) 100%)'
    },
  },
  {
    action: 'create:message',
    data: {
      icon: 'staff',
      title: 'DICA',
      category: 'STAFF',
      message: 'flavio diz: essa mensagem é um teste para ver se quebra o tamanho',
      color: "#37B5F0",
      boxColor: "radial-gradient(85.48% 409.68% at 96.01% -15.75%, rgba(55, 181, 240, 0.55) 0%, rgba(55, 181, 240, 0.00) 100%), radial-gradient(604.06% 271.23% at 1.29% -10.27%, #37B5F0 0%, rgba(55, 181, 240, 0.00) 100%), linear-gradient(158deg, #0E0E0E 14.84%, rgba(14, 14, 14, 0.00) 166.28%)",
      background: 'linear-gradient(0deg, rgba(55, 181, 240, 0.35) 0%, rgba(55, 181, 240, 0.35) 100%), linear-gradient(90deg, rgba(0, 0, 0, 0.75) 0%, rgba(0, 0, 0, 0.56) 100%)'
    },
  },
  {
    action: 'create:message',
    data: {
      icon: '911',
      title: 'EMERGÊNCIA',
      category: '911',
      message: 'Acidente na rodovia principal, enviem resgate imediato!',
      color: "#2E43E6",
      boxColor: "radial-gradient(85.48% 409.68% at 96.01% -15.75%, rgba(46, 67, 230, 0.55) 0%, rgba(46, 67, 230, 0.00) 100%), radial-gradient(604.06% 271.23% at 1.29% -10.27%, #2E43E6 0%, rgba(46, 67, 230, 0.00) 100%), linear-gradient(158deg, #0E0E0E 14.84%, rgba(14, 14, 14, 0.00) 166.28%)",
      background: 'linear-gradient(0deg, rgba(46, 67, 230, 0.35) 0%, rgba(46, 67, 230, 0.35) 100%), linear-gradient(90deg, rgba(0, 0, 0, 0.75) 0%, rgba(0, 0, 0, 0.56) 100%)'
    },
  },
  {
    action: 'create:message',
    data: {
      icon: 'ilegal',
      title: 'RÁDIO ILEGAL',
      category: 'ILEGAL',
      message: 'Preciso de reforço no ponto de venda, traga o material.',
      color: "#DDD",
      boxColor: "radial-gradient(85.48% 409.68% at 96.01% -15.75%, rgba(221, 221, 221, 0.35) 0%, rgba(221, 221, 221, 0.00) 100%), radial-gradient(604.06% 271.23% at 1.29% -10.27%, rgba(221, 221, 221, 0.80) 0%, rgba(221, 221, 221, 0.00) 100%), linear-gradient(158deg, #0E0E0E 14.84%, rgba(14, 14, 14, 0.00) 166.28%)",
      background: 'linear-gradient(90deg, rgba(0, 0, 0, 0.60) 0%, rgba(0, 0, 0, 0.45) 100%)'
    },
  },
  {
    action: 'create:message',
    data: {
      icon: 'pd',
      title: 'POLÍCIA',
      category: 'PD',
      message: 'Suspeito avistado na região central, todas as unidades em alerta.',
      color: "#1DBAE5",
      boxColor: "radial-gradient(85.48% 409.68% at 96.01% -15.75%, rgba(29, 186, 229, 0.55) 0%, rgba(29, 186, 229, 0.00) 100%), radial-gradient(604.06% 271.23% at 1.29% -10.27%, #1DBAE5 0%, rgba(29, 186, 229, 0.00) 100%), linear-gradient(158deg, #0E0E0E 14.84%, rgba(14, 14, 14, 0.00) 166.28%)",
      background: 'linear-gradient(0deg, rgba(29, 186, 229, 0.35) 0%, rgba(29, 186, 229, 0.35) 100%), linear-gradient(90deg, rgba(0, 0, 0, 0.75) 0%, rgba(0, 0, 0, 0.56) 100%)'
    },
  },
  {
    action: 'create:message',
    data: {
      icon: 'event',
      title: 'EVENTO',
      category: 'EVENTO',
      message: 'Corrida de rua começando em 5 minutos! Venha participar!',
      color: "#2E43E6",
      boxColor: "radial-gradient(85.48% 409.68% at 96.01% -15.75%, rgba(46, 67, 230, 0.55) 0%, rgba(46, 67, 230, 0.00) 100%), radial-gradient(604.06% 271.23% at 1.29% -10.27%, #2E43E6 0%, rgba(46, 67, 230, 0.00) 100%), linear-gradient(158deg, #0E0E0E 14.84%, rgba(14, 14, 14, 0.00) 166.28%)",
      background: 'linear-gradient(0deg, rgba(46, 67, 230, 0.35) 0%, rgba(46, 67, 230, 0.35) 100%), linear-gradient(90deg, rgba(0, 0, 0, 0.75) 0%, rgba(0, 0, 0, 0.56) 100%)'
    },
  },
  {
    action: 'create:message',
    data: {
      icon: 'congratulations',
      title: 'PARABÉNS',
      category: 'PARABÉNS',
      message: 'João alcançou o nível 100! Parabéns pela conquista!',
      color: "transparent",
      boxColor: "#fff",
      background: "linear-gradient(90deg, rgba(2,0,36,0.8) 0%, rgba(71,9,121,0.7) 37%, rgba(107,6,160,0.8) 54%, rgba(107,44,216,0.5) 81%, rgba(145,0,255,0.5) 100%)"
    },
  },
  {
    action: 'create:message',
    data: {
      icon: 'relationship',
      title: 'NAMORO',
      category: 'RELACIONAMENTO',
      message: 'Maria e Carlos começaram um relacionamento!',
      color: '#F92E3E',
      boxColor: 'radial-gradient(85.48% 409.68% at 96.01% -15.75%, rgba(249, 46, 62, 0.55) 0%, rgba(249, 46, 62, 0.00) 100%), radial-gradient(604.06% 271.23% at 1.29% -10.27%, #F92E3E 0%, rgba(249, 46, 62, 0.00) 100%), linear-gradient(158deg, #0E0E0E 14.84%, rgba(14, 14, 14, 0.00) 166.28%)',
      background: 'linear-gradient(0deg, rgba(249, 46, 62, 0.35) 0%, rgba(249, 46, 62, 0.35) 100%), linear-gradient(90deg, rgba(0, 0, 0, 0.75) 0%, rgba(0, 0, 0, 0.56) 100%)'
    },
  },
  {
    action: 'create:message',
    data: {
      icon: 'finishrelationship',
      title: 'TÉRMINO',
      category: 'FIM DE NAMORO',
      message: 'Ana e Pedro terminaram o relacionamento.',
      color: "#4D4D4D",
      boxColor: "#fff",
      background: "radial-gradient(85.48% 409.68% at 96.01% -15.75%, rgba(14, 14, 14, 0.55) 0%, rgba(77, 77, 77, 0.55) 100%), radial-gradient(604.06% 271.23% at 1.29% -10.27%, #4D4D4D 0%, #0E0E0E 100%), linear-gradient(158deg, #0E0E0E 14.84%, rgba(14, 14, 14, 0.00) 166.28%)"
    },
  },
  {
    action: 'create:message',
    data: {
      icon: 'cart',
      title: 'LOJA',
      category: 'LOJA',
      message: 'Você comprou uma Pistola por $5.000!',
      color: "#FCB315",
      boxColor: "linear-gradient(141deg, #FCB315 -66.94%, #5D00C0 100%), rgba(0, 0, 0, 0.60)",
      background: 'linear-gradient(150deg, rgba(252, 179, 21, 0.32) -48.01%, rgba(93, 0, 192, 0.80) 100%), linear-gradient(90deg, rgba(17, 17, 17, 0.90) 0%, rgba(11, 11, 11, 0.85) 100%)'
    },
  },
  {
    action: 'create:message',
    data: {
      icon: 'hospital',
      title: 'SAMU',
      category: 'HOSPITAL',
      message: 'Paciente estabilizado, encaminhando para o hospital central.',
      color: "#E53E3E",
      boxColor: "radial-gradient(85.48% 409.68% at 96.01% -15.75%, rgba(229, 62, 62, 0.55) 0%, rgba(229, 62, 62, 0.00) 100%), radial-gradient(604.06% 271.23% at 1.29% -10.27%, #E53E3E 0%, rgba(229, 62, 62, 0.00) 100%), linear-gradient(158deg, #0E0E0E 14.84%, rgba(14, 14, 14, 0.00) 166.28%)",
      background: 'linear-gradient(0deg, rgba(229, 62, 62, 0.35) 0%, rgba(229, 62, 62, 0.35) 100%), linear-gradient(90deg, rgba(0, 0, 0, 0.75) 0%, rgba(0, 0, 0, 0.56) 100%)'
    },
  },
  {
    action: 'create:message',
    data: {
      icon: 'crown',
      title: 'DOMINAÇÃO',
      category: 'DOMÍNIO',
      message: 'A facção Los Santos tomou controle do território Norte!',
      color: "#F6AD55",
      boxColor: "radial-gradient(85.48% 409.68% at 96.01% -15.75%, rgba(246, 173, 85, 0.55) 0%, rgba(246, 173, 85, 0.00) 100%), radial-gradient(604.06% 271.23% at 1.29% -10.27%, #F6AD55 0%, rgba(246, 173, 85, 0.00) 100%), linear-gradient(158deg, #0E0E0E 14.84%, rgba(14, 14, 14, 0.00) 166.28%)",
      background: 'linear-gradient(0deg, rgba(246, 173, 85, 0.35) 0%, rgba(246, 173, 85, 0.35) 100%), linear-gradient(90deg, rgba(0, 0, 0, 0.75) 0%, rgba(0, 0, 0, 0.56) 100%)'
    },
  },
  {
    action: 'create:message',
    data: {
      icon: 'telephone',
      title: 'TELEFONE',
      category: 'LIGAÇÃO',
      message: 'Você recebeu uma ligação de número desconhecido.',
      color: "#48BB78",
      boxColor: "radial-gradient(85.48% 409.68% at 96.01% -15.75%, rgba(72, 187, 120, 0.55) 0%, rgba(72, 187, 120, 0.00) 100%), radial-gradient(604.06% 271.23% at 1.29% -10.27%, #48BB78 0%, rgba(72, 187, 120, 0.00) 100%), linear-gradient(158deg, #0E0E0E 14.84%, rgba(14, 14, 14, 0.00) 166.28%)",
      background: 'linear-gradient(0deg, rgba(72, 187, 120, 0.35) 0%, rgba(72, 187, 120, 0.35) 100%), linear-gradient(90deg, rgba(0, 0, 0, 0.75) 0%, rgba(0, 0, 0, 0.56) 100%)'
    },
  },
  {
    action: 'create:message',
    data: {
      icon: 'domination',
      title: 'GUERRA',
      category: 'GUERRA',
      message: 'Guerra de território iniciada! Defendam suas posições!',
      color: "#E53E3E",
      boxColor: "radial-gradient(85.48% 409.68% at 96.01% -15.75%, rgba(229, 62, 62, 0.55) 0%, rgba(229, 62, 62, 0.00) 100%), radial-gradient(604.06% 271.23% at 1.29% -10.27%, #E53E3E 0%, rgba(229, 62, 62, 0.00) 100%), linear-gradient(158deg, #0E0E0E 14.84%, rgba(14, 14, 14, 0.00) 166.28%)",
      background: 'linear-gradient(0deg, rgba(229, 62, 62, 0.35) 0%, rgba(229, 62, 62, 0.35) 100%), linear-gradient(90deg, rgba(0, 0, 0, 0.75) 0%, rgba(0, 0, 0, 0.56) 100%)'
    },
  },
  {
    action: 'create:message',
    data: {
      icon: 'cart',
      title: 'COMPRAS',
      category: 'COMPRAS',
      message: 'Você adquiriu o pacote VIP Premium por 30 dias!',
      color: '#E5AE1E',
      boxColor: 'linear-gradient(135deg, #E6AE1E -23.4%, rgba(230, 174, 30, 0.40) 129.13%), rgba(0, 0, 0, 0.60)',
      background: 'linear-gradient(235deg, rgba(230, 174, 30, 0.46) 43.18%, rgba(230, 174, 30, 0.14) 108.06%)'
    },
  },
]);

export default function App() {
  let timeout: any;
  const chat = useRef<HTMLDivElement | null>(null);
  const input = useRef<HTMLInputElement | null>(null);

  const [messages, setMessages] = useState<IMessage[]>([]);

  const [visibled, setVisibled] = useState(isEnvBrowser());
  const [emojiVisibled, setEmojiVisibled] = useState(false);
  const [inputVisibled, setInputVisibled] = useState(isEnvBrowser());

  const [channels, setChannels] = useState<string[]>([]);
  const [channelColors, setChannelColors] = useState<Record<string, string>>({});
  const [activeChannel, setActiveChannel] = useState("Local");

  const { history, historyIndex, setHistory, setHistoryIndex } = useHistory();

  const scrollToBottom = useCallback(() => {
    if (chat.current && chat.current.lastElementChild) {
      chat.current.lastElementChild.scrollIntoView()
    }
  }, []);

  const handleEmojiSelect = useCallback((emoji: any) => {
    if (input.current) input.current.value += emoji.native
    setEmojiVisibled(false);
  }, []);

  const handleSend = () => {
    if (!input.current) return

    setHistory((prev) => [input.current!.value, ...prev]);
    fetchNui("NewMessage", { channel: activeChannel, message: input.current.value }, true);

    setHistoryIndex(-1);
    setInputVisibled(false);
    setChannels([]);
    setActiveChannel("Local");
    input.current.value = ''
    if (timeout) clearTimeout(timeout);
  };

  listener("create:message", (data) => {
    let message = {
      ...data,
      created_at: new Date(),
    };
    setMessages((messages) => [...messages, message]);

    setVisibled(true);

    if (timeout) clearTimeout(timeout);
    setTimeout(scrollToBottom, 100);
  });

  listener("clear:messages", () => setMessages([]));

  listener("chat:show", (data: any) => {
    if (input.current) input.current.value = ''

    const permissions = data?.permissions || [];
    const colors = data?.channelColors || {};
    setChannels(permissions);
    setChannelColors(colors);
    setActiveChannel("Local");

    setVisibled(true);
    setInputVisibled(true);

    if (timeout) clearTimeout(timeout);

    scrollToBottom();
    setTimeout(() => {
      input.current?.focus();
    }, 200);

    setHistoryIndex(-1);
  });

  listener("chat:hide", () => {
    setVisibled(false);
    setInputVisibled(false);
    setChannels([]);
    setChannelColors({});
    setActiveChannel("Local");
  });

  useEffect(() => {
    const handleKeyDown = (e: KeyboardEvent) => {
      if (e.code === "PageUp") {
        e.preventDefault();
        if (chat.current) {
          chat.current.scrollTop -= chat.current.clientHeight;
        }
      } else if (e.code === "PageDown") {
        e.preventDefault();
        if (chat.current) {
          chat.current.scrollTop += chat.current.clientHeight;
        }
      } else if (e.code === "Escape") {
        e.preventDefault();
        setInputVisibled(false);
        setChannels([]);
        setActiveChannel("Local");
        fetchNui("CloseChat");
      } else if (e.code === "ArrowDown") {
        e.preventDefault();
        if (historyIndex > 0) {
          if (input.current) input.current.value = history[historyIndex - 1]
          setHistoryIndex(historyIndex - 1);
        } else {
          if (input.current) input.current.value = history[0]
        }
      } else if (e.code === "ArrowUp") {
        e.preventDefault();
        if (historyIndex < history.length - 1) {
          if (input.current) input.current.value = history[historyIndex + 1]
          setHistoryIndex(historyIndex + 1);
        } else {
          if (input.current) input.current.value = history[0]
        }
      }
    };

    window.addEventListener("keydown", handleKeyDown);
    return () => window.removeEventListener("keydown", handleKeyDown);
  }, [history, historyIndex, setHistory, setHistoryIndex]);

  useEffect(() => {
    timeout = setTimeout(() => {
      if (!inputVisibled) setVisibled(false);
    }, 10 * 1000);

    return () => clearTimeout(timeout);
  }, [messages, inputVisibled, visibled]);

  return (
    <div
      className={clsx(
        "w-[22rem] flex flex-col gap-1.5 absolute top-[1.5rem] left-[1.5rem] overflow-visible transition-all duration-500 ease-out",
        !visibled && "opacity-0 translate-x-[-4px] pointer-events-none"
      )}
    >
      <div
        ref={chat}
        className="overflow-y-auto overflow-x-visible flex flex-col gap-[5px] h-[16rem] max-h-[16rem] w-full"
      >
        {messages.map((message, index) => (
          <Message key={Number(message.created_at)} {...message} />
        ))}
      </div>
      <Input
        ref={input}
        handleSend={handleSend}
        inputVisibled={inputVisibled}
        emojiVisibled={emojiVisibled}
        setInputVisibled={setInputVisibled}
        setEmojiVisibled={setEmojiVisibled}
        channels={channels}
        channelColors={channelColors}
        activeChannel={activeChannel}
        setActiveChannel={setActiveChannel}
      />
      {emojiVisibled && (
        <div className="absolute scale-75 -bottom-[27.5rem] -right-[17rem]">
          <Picker data={data} onEmojiSelect={handleEmojiSelect} />
        </div>
      )}
    </div>
  );
}
