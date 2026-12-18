interface LineupHeaderProps {
  title: string;
  description: string;
}

export function LineupHeader({ title, description }: LineupHeaderProps) {
  return (
    <>
      <div className="flex items-center gap-3">
        <svg
          width="1rem"
          height="1rem"
          viewBox="0 0 16 16"
          fill="none"
          xmlns="http://www.w3.org/2000/svg"
        >
          <path
            d="M2 0L0 2L5.75 7.75L3.5 10H0C0 11.5913 0.632141 13.1174 1.75736 14.2426C2.88258 15.3679 4.4087 16 6 16V12.5L8.25 10.25L14 16L16 14L13.143 6.857L15.172 4.828C15.6849 4.294 15.9681 3.58019 15.9606 2.83979C15.9532 2.09939 15.6557 1.39142 15.1321 0.86785C14.6086 0.344282 13.9006 0.0468492 13.1602 0.0393987C12.4198 0.0319481 11.706 0.315073 11.172 0.828L9.142 2.858L2 0Z"
            fill="var(--primary-color)"
          />
        </svg>
        <h6 className="text-white text-sm">{title}</h6>
      </div>
      <p className="mt-6 text-xs text-white font-light">
        {description}
      </p>
    </>
  );
}