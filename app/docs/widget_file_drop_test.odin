#+test
package oni_docs

import "core:strings"
import "core:testing"
import "core:unicode/utf8"
import o "../../oni"
import w "../../oni/widgets"
import g "../globlas"

@(test)
file_drop_page_owns_bounded_path_labels_and_releases_them_on_reset :: proc(t: ^testing.T) {
	engine := new(o.State)
	defer free(engine)
	app := new(g.Global_State)
	defer free(app)
	o.Bind(engine, &app.theme)
	g.app = app
	defer {
		file_drop_docs_shutdown()
		o.Shutdown()
		o.Bind(nil, nil)
		g.app = nil
	}

	long := strings.repeat("画像", 100, context.temp_allocator)
	paths := [10]string{"/tmp/first.txt", long, "/tmp/3.txt", "/tmp/4.txt", "/tmp/5.txt", "/tmp/6.txt", "/tmp/7.txt", "/tmp/8.txt", "/tmp/9.txt", "/tmp/10.txt"}
	for _ in 0 ..< 3 {
		file_drop_docs_on_drop(w.File_Drop_Event{status = .Selected, paths = paths[:]})
		testing.expect_value(t, app.file_drop_docs.count, 10)
		testing.expect_value(t, app.file_drop_docs.labels[0], "/tmp/first.txt")
		testing.expect(t, len(app.file_drop_docs.labels[1]) <= 192)
		testing.expect(t, utf8.valid_string(app.file_drop_docs.labels[1]))
	}
	file_drop_docs_on_drop({status = .Failed, error_code = .Queue_Full})
	testing.expect_value(t, app.file_drop_docs.status, .Failed)
	testing.expect_value(t, app.file_drop_docs.labels[0], "/tmp/first.txt")
	file_drop_docs_shutdown()
	for label in app.file_drop_docs.labels { testing.expect_value(t, label, "") }
	testing.expect_value(t, app.file_drop_docs.count, 0)
}
