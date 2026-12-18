interface Props {
  rpm: number
}

export default function Speedometer ({ rpm } : Props) {
  return (
    <>
      <svg className="transition-all ease-in" width="242" height="212" viewBox="0 0 242 212" fill="none" xmlns="http://www.w3.org/2000/svg">
        <path d="M46.4213 205.228C29.4824 190.229 17.4592 170.472 11.9217 148.535C6.38414 126.598 7.58953 103.501 15.3805 82.2603C23.1714 61.0192 37.1858 42.6207 55.5941 29.4669C74.0023 16.3131 95.9489 9.01529 118.568 8.52628C141.188 8.03727 163.43 14.3798 182.389 26.7257C201.348 39.0717 216.145 56.8473 224.847 77.7319C233.548 98.6165 235.751 121.64 231.166 143.795C226.582 165.951 215.424 186.209 199.149 201.926" stroke="url(#paint0_linear_32_103)" pathLength="100.01" strokeDasharray="100.01" strokeDashoffset="0" strokeWidth="17"/>
        <path style={{ transition: 'all .25s ease', strokeDashoffset: (100 - rpm) }} d="M46.4213 205.228C29.4824 190.229 17.4592 170.472 11.9217 148.535C6.38414 126.598 7.58953 103.501 15.3805 82.2603C23.1714 61.0192 37.1858 42.6207 55.5941 29.4669C74.0023 16.3131 95.9489 9.01529 118.568 8.52628C141.188 8.03727 163.43 14.3798 182.389 26.7257C201.348 39.0717 216.145 56.8473 224.847 77.7319C233.548 98.6165 235.751 121.64 231.166 143.795C226.582 165.951 215.424 186.209 199.149 201.926" stroke="url(#paint0_linear_32_105)" pathLength="100.01" strokeDasharray="100.01" strokeWidth="17"/>
        <defs>
        <linearGradient id="paint0_linear_32_105" x1="121" y1="0" x2="121" y2="242" gradientUnits="userSpaceOnUse">
        <stop stopColor="var(--primary-color)"/>
        <stop offset="1" stopColor="var(--primary-color-neutral)" stopOpacity="0"/>
        </linearGradient>
        <linearGradient id="paint0_linear_32_103" x1="121" y1="0" x2="121" y2="242" gradientUnits="userSpaceOnUse">
        <stop stopColor="rgba(0, 0, 0, 0.35)"/>
        <stop offset="1" stopColor="#D9D9D9" stopOpacity="0"/>
        </linearGradient>
        </defs>
        </svg>
    </>
  )
}