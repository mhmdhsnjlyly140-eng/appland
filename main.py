from kivy.app import App
from kivy.uix.boxlayout import BoxLayout
from kivy.uix.label import Label
from kivy.uix.textinput import TextInput
from kivy.uix.button import Button
from kivy.uix.popup import Popup


class MyApp(App):
    def build(self):
        layout = BoxLayout(orientation='vertical', padding=20, spacing=10)

        layout.add_widget(Label(text='برنامه تست من', font_size='24sp'))

        self.name_input = TextInput(hint_text='نام برنامه را وارد کنید', multiline=False)
        layout.add_widget(self.name_input)

        self.desc_input = TextInput(hint_text='توضیحات را وارد کنید', multiline=False)
        layout.add_widget(self.desc_input)

        btn = Button(text='دریافت APK', size_hint=(1, 0.2))
        btn.bind(on_press=self.show_popup)
        layout.add_widget(btn)

        return layout

    def show_popup(self, instance):
        popup = Popup(
            title='تأیید',
            content=Label(text='آیا می‌خواهید این برنامه را دانلود کنید؟'),
            size_hint=(0.8, 0.4)
        )
        popup.open()


if __name__ == '__main__':
    MyApp().run()
