import { observe } from "./hooks/observe"
import { useNui } from "./stores/useNui"
import { usePercentage } from "./stores/usePercentage"
import { useTotalPrice } from "./stores/useTotalPrice"
import { usePumpMenu, type PumpMenuPayload } from "./stores/usePumpMenu"
import { useGalaoPercentage } from "./stores/useGalaoPercentage"

export function Listners() {
    const { set: setNui } = useNui()
    observe('ui:set.nui', setNui)

    const { set: setPercentage } = usePercentage()
    observe<number>('ui:percentage', setPercentage)

    const { set: setTotalPrice } = useTotalPrice()
    observe<number>('ui:totalPrice', setTotalPrice)

    const setPumpMenu = usePumpMenu((s) => s.setFromNui)
    observe<PumpMenuPayload>("ui:pumpMenu", (d) => {
      if (d) setPumpMenu(d)
    })

    const { set: setGalaoPercentage } = useGalaoPercentage()
    observe<number>('ui:galaoPercentage', setGalaoPercentage)

    return <></>
}