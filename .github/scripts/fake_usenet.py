"""A tiny Usenet server with a few made-up spots, to test the app without a subscription."""

import socketserver
import sys
import time

USERNAME, PASSWORD, COUNT = sys.argv[1], sys.argv[2], int(sys.argv[3])
START = int(time.time()) - 86400


def headers(number: int) -> dict[str, str]:
    date = START + number
    title = f"Example.Show.S01E{number:02d}.1080p.WEB.h264-TEST"
    # Only the newest spots say what they are. Older spots on Spotnet often lack
    # this, so a whole batch can be without a single category.
    z, kind = ("z01", "<Sub>01z01</Sub>") if number > COUNT - 20 else ("", "")
    return {
        "Subject": title,
        "From": f"tester <key.signature@17a09b04c10d01{z}.123456789.10.{date}.x.y.signature>",
        "Date": time.strftime("%a, %d %b %Y %H:%M:%S +0000", time.gmtime(date)),
        "Message-ID": f"<spot{number}@example.test>",
        "X-XML": (
            "<Spotnet><Posting><Key>7</Key>"
            f"<Created>{date}</Created><Poster>tester</Poster><Title>{title}</Title>"
            "<Description>Test spot</Description><Size>123456789</Size>"
            "<Category>01<Sub>01a09</Sub><Sub>01b04</Sub>{kind}</Category>"
            f"<NZB><Segment>nzb{number}@example.test</Segment></NZB></Posting></Spotnet>"
        ),
    }


class Handler(socketserver.StreamRequestHandler):
    def send(self, *lines: str) -> None:
        self.wfile.write("".join(f"{line}\r\n" for line in lines).encode())

    def handle(self) -> None:
        user = None
        logged_in = False
        self.send("200 ready")
        while line := self.rfile.readline():
            command, _, rest = line.decode().rstrip("\r\n").partition(" ")
            command = command.upper()
            if command == "AUTHINFO":
                kind, _, value = rest.partition(" ")
                if kind.upper() == "USER":
                    user = value
                    self.send("381 password required")
                else:
                    logged_in = (user, value) == (USERNAME, PASSWORD)
                    self.send("281 welcome" if logged_in else "481 wrong login")
            elif command == "QUIT":
                self.send("205 bye")
                return
            elif command in ("CAPABILITIES", "MODE", "DATE"):
                self.send("500 not supported")
            elif not logged_in:
                self.send("480 login required")
            elif command == "GROUP":
                self.send(f"211 {COUNT} 1 {COUNT} {rest}")
            elif command in ("XOVER", "OVER"):
                self.send("224 overview follows")
                for number in self.numbers(rest):
                    h = headers(number)
                    self.send("\t".join([str(number), h["Subject"], h["From"], h["Date"], h["Message-ID"], "", "1000", "10"]))
                self.send(".")
            elif command in ("XHDR", "HDR"):
                name, _, span = rest.partition(" ")
                self.send("221 headers follow" if command == "XHDR" else "225 headers follow")
                for number in self.numbers(span):
                    self.send(f"{number} {headers(number)[name.title()]}")
                self.send(".")
            elif command == "HEAD":
                number = int(rest.removeprefix("<spot").partition("@")[0])
                self.send(f"221 {number} {rest}", *(f"{k}: {v}" for k, v in headers(number).items()), ".")
            else:
                self.send("500 not supported")

    @staticmethod
    def numbers(span: str) -> range:
        first, _, last = span.partition("-")
        return range(max(1, int(first)), min(COUNT, int(last or first)) + 1)


class Server(socketserver.ThreadingTCPServer):
    allow_reuse_address = True
    daemon_threads = True


Server(("0.0.0.0", 1119), Handler).serve_forever()
