using System;
using System.IO;
using System.Linq;
using System.Speech.Synthesis;
using System.Text;
using System.Threading;
using System.Threading.Tasks;
using System.Windows.Forms;

namespace 默写助手
{
    public partial class Form1 : Form
    {
        private CancellationTokenSource playback;

        public Form1()
        {
            InitializeComponent();
            comboBox1.SelectedIndex = 0;
            comboBox2.SelectedItem = "3";
            comboBox3.SelectedItem = "整体循环";
            comboBox4.SelectedIndex = 0;
        }

        private void button2_Click(object sender, EventArgs e)
        {
            var word = textBox1.Text.Trim();
            if (word.Length == 0)
                return;

            dataGridView1.Rows.Add(word);
            textBox1.Clear();
            textBox1.Select();
        }

        private void button4_Click(object sender, EventArgs e)
        {
            dataGridView1.Rows.Clear();
            button3.Enabled = false;
            textBox1.Select();
        }

        private void dataGridView1_CellClick(object sender, DataGridViewCellEventArgs e)
        {
            button3.Enabled = e.RowIndex >= 0;
        }

        private void button5_Click(object sender, EventArgs e)
        {
            using (var dialog = new OpenFileDialog())
            {
                dialog.DefaultExt = "txt";
                dialog.Filter = "文本文件 (*.txt)|*.txt";
                if (dialog.ShowDialog(this) != DialogResult.OK)
                    return;

                string[] words;
                try
                {
                    words = File.ReadAllLines(dialog.FileName, new UTF8Encoding(false, true))
                        .Select(line => line.Trim())
                        .Where(line => line.Length > 0)
                        .ToArray();
                }
                catch (Exception error) when (error is IOException ||
                    error is UnauthorizedAccessException || error is DecoderFallbackException)
                {
                    MessageBox.Show(this, "无法读取词表。请确认文件可读取，并以 UTF-8 编码保存。", Text);
                    return;
                }

                if (words.Length == 0)
                {
                    MessageBox.Show(this, "文件没有可朗读的内容。", Text);
                    return;
                }

                dataGridView1.Rows.Clear();
                foreach (var word in words)
                    dataGridView1.Rows.Add(word);
                button3.Enabled = false;
            }
        }

        private void button3_Click(object sender, EventArgs e)
        {
            if (dataGridView1.CurrentRow != null)
                dataGridView1.Rows.Remove(dataGridView1.CurrentRow);
            button3.Enabled = false;
        }

        private async void button6_Click(object sender, EventArgs e)
        {
            if (playback != null)
            {
                playback.Cancel();
                return;
            }

            if (comboBox1.SelectedIndex < 0 || comboBox3.SelectedIndex < 0 ||
                !int.TryParse(comboBox2.Text, out int interval) ||
                !int.TryParse(comboBox4.Text, out int repeats))
            {
                MessageBox.Show(this, "请选择语言、间隔、循环方式和次数。", Text);
                return;
            }

            var words = dataGridView1.Rows.Cast<DataGridViewRow>()
                .Select(row => row.Cells[0].Value as string)
                .Where(word => !string.IsNullOrWhiteSpace(word))
                .ToArray();
            if (words.Length == 0)
            {
                MessageBox.Show(this, "请先录入或导入默写内容。", Text);
                return;
            }

            var language = comboBox1.Text;
            var individual = comboBox3.Text == "单个循环";
            using (var cancellation = new CancellationTokenSource())
            {
                playback = cancellation;
                SetPlaying(true);
                try
                {
                    using (var speech = new SpeechSynthesizer())
                    {
                        if (!SelectVoice(speech, language))
                        {
                            MessageBox.Show(this, "缺少" + language + "桌面语音，请在 Windows 语音设置中安装对应语言的语音。", Text);
                            return;
                        }

                        speech.Rate = -3;
                        for (var step = 0; step < words.Length * repeats; step++)
                        {
                            var index = individual ? step / repeats : step % words.Length;
                            await SpeakAsync(speech, words[index], cancellation.Token);
                            await Task.Delay(TimeSpan.FromSeconds(interval), cancellation.Token);
                        }
                    }

                    MessageBox.Show(this, "默写完成", Text);
                }
                catch (OperationCanceledException)
                {
                    // The stop button and window close both cancel playback.
                }
                catch (Exception error)
                {
                    MessageBox.Show(this, "无法朗读。请检查 Windows 语音和音频输出。\n" + error.Message, Text);
                }
                finally
                {
                    playback = null;
                    if (!IsDisposed && !Disposing)
                        SetPlaying(false);
                }
            }
        }

        protected override void OnFormClosing(FormClosingEventArgs e)
        {
            base.OnFormClosing(e);
            if (!e.Cancel)
                playback?.Cancel();
        }

        private void SetPlaying(bool playing)
        {
            foreach (var control in new Control[] { textBox1, button2, button4, button5, dataGridView1,
                comboBox1, comboBox2, comboBox3, comboBox4 })
                control.Enabled = !playing;
            button3.Enabled = !playing && dataGridView1.CurrentRow != null;
            button6.Text = playing ? "停止" : "开始";
        }

        private static bool SelectVoice(SpeechSynthesizer speech, string language)
        {
            string locale;
            string preferred;
            switch (language)
            {
                case "语文":
                    locale = "zh-CN";
                    preferred = "Microsoft Huihui Desktop";
                    break;
                case "英语":
                    locale = "en-US";
                    preferred = "Microsoft Zira Desktop";
                    break;
                default:
                    locale = "ja-JP";
                    preferred = "Microsoft Haruka Desktop";
                    break;
            }

            var voices = speech.GetInstalledVoices()
                .Where(voice => voice.Enabled && voice.VoiceInfo.Culture.TwoLetterISOLanguageName == locale.Substring(0, 2))
                .Select(voice => voice.VoiceInfo)
                .ToArray();
            var match = voices.FirstOrDefault(voice => voice.Name == preferred)
                ?? voices.FirstOrDefault(voice => voice.Culture.Name == locale)
                ?? voices.FirstOrDefault();
            if (match == null)
                return false;

            speech.SelectVoice(match.Name);
            return true;
        }

        private static async Task SpeakAsync(SpeechSynthesizer speech, string word, CancellationToken cancellation)
        {
            var completion = new TaskCompletionSource<object>(TaskCreationOptions.RunContinuationsAsynchronously);
            EventHandler<SpeakCompletedEventArgs> completed = (sender, e) =>
            {
                if (e.Error != null)
                    completion.TrySetException(e.Error);
                else if (e.Cancelled)
                    completion.TrySetCanceled();
                else
                    completion.TrySetResult(null);
            };

            speech.SpeakCompleted += completed;
            try
            {
                using (cancellation.Register(() => completion.TrySetCanceled()))
                {
                    cancellation.ThrowIfCancellationRequested();
                    speech.SpeakAsync(word);
                    try
                    {
                        await completion.Task;
                    }
                    catch (OperationCanceledException)
                    {
                        speech.SpeakAsyncCancelAll();
                        throw;
                    }
                }
            }
            finally
            {
                speech.SpeakCompleted -= completed;
            }
        }
    }
}
