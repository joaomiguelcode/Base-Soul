import PlayerInfos from "@/components/player-infos";
import Compass from "../components/compass";
import TopInfos from "../components/top-infos";
import NotifyKill from "@/components/notify-kill";
import PlayerDeath from "@/components/player-death";
import GasClosing from "@/components/gas-closing";
import VictoryScreen from "@/components/victory-screen";
import { getAssetUrl } from "@/utils/getAssetUrl";

export default function Home() {
	return (
		<div>
			<img src={getAssetUrl('/logo/logo.png')} className="h-[4.625rem] absolute left-1/2 -translate-x-1/2 top-32" alt="" />
			<TopInfos />
			<GasClosing />
			<PlayerInfos />
			<PlayerDeath />
			<VictoryScreen />
			<NotifyKill />
			<div className="mt-20">
				<Compass />
			</div>
		</div>
	);
}
