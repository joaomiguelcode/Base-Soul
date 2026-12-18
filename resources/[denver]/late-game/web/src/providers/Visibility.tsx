import { useQueryClient } from "@tanstack/react-query";
import clsx from "clsx";
import { AnimatePresence, motion } from "framer-motion";
import type React from "react";
import {
	type Context,
	createContext,
	useContext,
	useEffect,
	useState,
} from "react";
import { useNavigate } from "react-router-dom";
import { observe } from "../hooks/observe";
import { animations } from "../utils/animations";
import { isEnvBrowser } from "../utils/misc";

type VisibilityProviderValue = {};

const VisibilityContext = createContext<VisibilityProviderValue | null>(null);

export const VisibilityProvider: React.FC<{ children: React.ReactNode }> = ({
	children,
}) => {
	const [visible, setVisible] = useState(isEnvBrowser());
	const queryClient = useQueryClient();
	const navigate = useNavigate();

	observe("open", () => {
		setVisible(true);
	});

	observe("navigate", (path) => {
		navigate(path);
	});

	observe("update", (data) => {
		queryClient.invalidateQueries({ queryKey: [data] });
	});

	observe("close", () => setVisible(false));

	return (
		<VisibilityContext.Provider value={{}}>
			{visible && (
				<div
					className={clsx(
						"w-screen h-screen antialiased bg-cover grid place-items-center",
						"bg-no-repeat bg-center bg-cover",
						isEnvBrowser() && "bg-zinc-700",
					)}
				>
					<AnimatePresence>
						{visible && (
							<motion.div
								className=""
								variants={animations.fadeIn}
								initial="initial"
								animate="animate"
								exit="exit"
							>
								{children}
							</motion.div>
						)}
					</AnimatePresence>
				</div>
			)}
		</VisibilityContext.Provider>
	);
};

export const useVisibility = () =>
	useContext<VisibilityProviderValue>(
		VisibilityContext as Context<VisibilityProviderValue>,
	);
