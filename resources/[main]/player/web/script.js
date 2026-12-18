$(document).ready(() => {
    window.addEventListener('message', function ({data}) {
        if(data.action == 'donationurl'){
            opendonationurl()
        }
    });
})

const opendonationurl = () => {
    window.invokeNative("openUrl", "https://soulrpgg.com.br/")
}